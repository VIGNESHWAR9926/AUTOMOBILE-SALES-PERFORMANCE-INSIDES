create database if not exists automobile_analysis;
use automobile_analysis;
show databases;

create table auto_sales (
    sale_id int auto_increment primary key,
    month date not null,
    year int not null,
    month_number int not null,
    state varchar(100) not null,
    region varchar(50),
    vehicle_id int not null,
    brand varchar(100),
    model varchar(100),
    vehicle_segment varchar(50),
    fuel_type varchar(50),
    units_sold int,
    average_selling_price decimal(15,2),
    gross_revenue decimal(18,2),
    discount decimal(18,2) ,
    net_revenue decimal(18,2),
    estimated_cost decimal(18,2),
    gross_profit decimal(18,2),
    revenue_per_vehicle decimal(15,2),
    profit_margin decimal(10,2),
    sales_category varchar(50),
    service_visits int,
    customer_satisfaction_rating decimal(3,2)
        
);

#1. Brand Dimension
create table dim_brand (
    brand_id int auto_increment primary key,
    brand_name varchar(100) unique not null);

insert into dim_brand (brand_name) select distinct brand
from auto_sales where brand is not null order by brand;


# 2. Fuel Dimension
create table dim_fuel (
    fuel_id int auto_increment primary key,
    fuel_type varchar(50) unique not null);

insert into dim_fuel (fuel_type) select distinct fuel_type
from auto_sales where fuel_type is not null order by fuel_type;


 #3. Region Dimension
create table dim_region (
    region_id int auto_increment primary key,
    region_name varchar(50) unique not null);

insert into dim_region (region_name) select distinct region
from auto_sales where region is not null order by region;


#4. Vehicle Segment Dimension
create table dim_segment (
    segment_id int auto_increment primary key,
    segment_name varchar(50) unique not null);

insert into dim_segment (segment_name) select distinct vehicle_segment
FROM auto_sales WHERE vehicle_segment is not null order by vehicle_segment;

select * from dim_brand;
select * from dim_fuel;
select * from dim_region;
select * from dim_segment;
 


alter table auto_sales modify column vehicle_id varchar(20) not null;
show tables;
select count(*) from auto_sales;

select * from auto_sales limit 10;

select
count(*) as total_records,
count(distinct state) as total_states,
count(distinct brand) as total_brands,
count(distinct model) as total_models,
count(distinct fuel_type) as total_fuel_types,
count(distinct region) as total_regions,
count(distinct vehicle_segment) as total_segments,
min(month) as first_month,
max(month) as last_month
from auto_sales;


alter table auto_sales
add column brand_id int,
add column fuel_id int,
add column region_id int,
add column segment_id int;

update auto_sales a join dim_brand b
on a.brand = b.brand_name set a.brand_id = b.brand_id;

update auto_sales a join dim_fuel f
on a.fuel_type = f.fuel_type set a.fuel_id = f.fuel_id;

update auto_sales a join dim_region r
on a.region = r.region_name set a.region_id = r.region_id;

update auto_sales a join dim_segment s
on a.vehicle_segment = s.segment_name set
 a.segment_id = s.segment_id;

select brand, brand_id, fuel_type,
fuel_id, region, region_id,
vehicle_segment, segment_id
from auto_sales
limit 20;


# Brand Relationship
alter table auto_sales add constraint fk_auto_brand
foreign key (brand_id) references dim_brand(brand_id);

# Fuel Relationship
alter table auto_sales add constraint fk_auto_fuel
foreign key (fuel_id) references dim_fuel(fuel_id);

# Region Relationship
alter table auto_sales add constraint fk_auto_region
foreign key (region_id) references dim_region(region_id);

# Segment Relationship
alter table auto_sales add constraint fk_auto_segment
foreign key (segment_id) references dim_segment(segment_id);


select
table_name,
column_name,
constraint_name, 
REFERENCED_TABLE_NAME,
REFERENCED_COLUMN_NAME
from INFORMATION_SCHEMA.KEY_COLUMN_USAGE
where TABLE_SCHEMA = 'automobile_analysis'
and REFERENCED_TABLE_NAME is not null;


#Brand-wise total sales revenue 
select b.brand_name,
sum(a.units_sold) as total_units_sold,
sum(a.net_revenue) as total_revenue,
sum(a.gross_profit) as total_profit
from auto_sales a inner join dim_brand b
on a.brand_id = b.brand_id
group by b.brand_name
order by total_revenue DESC;

#fuel types wise sales details
select f.fuel_type,
sum(a.units_sold) as total_units,
sum(a.net_revenue) as total_revenue
from dim_fuel f left join auto_sales a
on f.fuel_id = a.fuel_id
group by f.fuel_type
order by total_revenue DESC; 


#Region and brand wise sales performance 
select  r.region_name, b.brand_name,
sum(a.units_sold) as total_units,
sum(a.net_revenue) as total_revenue,
sum(a.gross_profit) as total_profit
from auto_sales a inner join dim_brand b
on a.brand_id = b.brand_id
inner join dim_region r
on a.region_id = r.region_id
group by  r.region_name, b.brand_name
order by total_revenue DESC;

#Table join
select b.brand_name, f.fuel_type, r.region_name, s.segment_name,
sum(a.units_sold) as total_units,
sum(a.net_revenue) as total_revenue
from auto_sales a join dim_brand b
on a.brand_id = b.brand_id
join dim_fuel f on a.fuel_id = f.fuel_id
join dim_region r  on a.region_id = r.region_id
join dim_segment s on a.segment_id = s.segment_id
group by b.brand_name, f.fuel_type, r.region_name, s.segment_name;
    

#Above Average Revenue Brands
select  b.brand_name,
sum(a.net_revenue) as total_revenue
from auto_sales a join  dim_brand b
on a.brand_id = b.brand_id
group by b.brand_name
having sum(a.net_revenue) >
(select avg(brand_revenue) 
from (select sum(net_revenue) as brand_revenue
from auto_sales  group by brand_id
) as revenue_data)
order by total_revenue DESC;



#Highest Selling Vehicle
select  model,
sum(units_sold) as total_units_sold
from auto_sales group by model
having sum(units_sold) =
(select max(total_sales) from
(select sum(units_sold) as total_sales
from auto_sales  group by model) as vehicle_sales);

#Above Average Profit States
select state,
sum(gross_profit) as total_profit
from auto_sales group by state
having sum(gross_profit) >
(select avg(state_profit) from
(select sum(gross_profit) as state_profit
from auto_sales group by state) as profit_data)
order by total_profit DESC;

#Brands with Highest Revenue
select b.brand_name,
sum(a.net_revenue) as total_revenue
from auto_sales a join dim_brand b
on a.brand_id = b.brand_id
group by b.brand_name having sum(a.net_revenue) =
(select max(total_revenue) from
(select sum(net_revenue) as total_revenue
from auto_sales group by brand_id) as brand_data);


#Vehicles with Above Average Profit Margin
select model,
avg(profit_margin) as avg_profit_margin
from auto_sales group by model
having avg(profit_margin) >
(select avg(profit_margin) from auto_sales)
order by avg_profit_margin DESC;

#Brand Performance Ranking
select brand, total_revenue, row_number() 
over(order by total_revenue DESC) as row_num,
rank() over(order by total_revenue DESC) as revenue_rank,
dense_rank() over(order by total_revenue DESC) as dense_ranks
from (select brand,
sum(net_revenue) as total_revenue
from auto_sales
group by brand)as brand_analysis;

#Monthly Sales Trend Analysis
select month, monthly_sales,
lag(monthly_sales) over(order by month) as previous_month_sales,
lead(monthly_sales) over(order by month) as next_month_sales,
sum(monthly_sales) over(order by month
rows between unbounded preceding and current row) as cumulative_sales
from (select month,
sum(units_sold) as monthly_sales 
from auto_sales group by month) as monthly_analysis;


#Region-wise Brand Performance
select region, brand, total_units,
rank() over(partition by region
order by total_units DESC) as region_rank,
avg(total_units) over(partition by region) as region_average_sales
from(select region, brand,
sum(units_sold) as total_units
from auto_sales group by region, brand) as regional_analysis;


#Complete  Analysis
select b.brand_name as Brand,
r.region_name as Region,
a.state as State,
f.fuel_type as Fuel_Type,
s.segment_name as Vehicle_Segment,
sum(a.units_sold) as Total_Units_Sold,
round(sum(a.gross_revenue), 2) as Gross_Revenue,
round(sum(a.discount), 2) as Total_Discount,
round(sum(a.net_revenue), 2) as Net_Revenue,
round(sum(a.gross_profit), 2) as Total_Profit,
round(sum(a.gross_profit) / nullif(sum(a.net_revenue), 0) * 100,2) as Profit_Margin_Percentage,
round(avg(a.customer_satisfaction_rating), 2)as Customer_Satisfaction,
sum(a.service_visits) as Total_Service_Visits
FROM auto_sales a
left join dim_brand b
on a.brand_id = b.brand_id
left join dim_region r
on a.region_id = r.region_id
left join dim_fuel f
on a.fuel_id = f.fuel_id
left join dim_segment s
on a.segment_id = s.segment_id
group by
    b.brand_name,
    r.region_name,
    a.state,
    f.fuel_type,
    s.segment_name
order by Net_Revenue desc;
    
#end of analysis 





   











