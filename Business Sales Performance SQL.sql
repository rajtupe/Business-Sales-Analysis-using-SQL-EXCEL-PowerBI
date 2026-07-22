create database superstore_db;
use superstore_db;

create table orders (
    row_id int primary key,
    order_id varchar(20) not null,
    order_date date not null,
    ship_date date not null,
    ship_mode varchar(20) not null,
    customer_id varchar(20) not null,
    customer_name varchar(100) not null,
    segment varchar(20) not null,
    country varchar(50) not null,
    city varchar(50) not null,
    state varchar(50) not null,
    postal_code varchar(10),
    region varchar(20) not null,
    product_id varchar(20) not null,
    category varchar(30) not null,
    sub_category varchar(30) not null,
    product_name varchar(200) not null,
    sales decimal(10,2) not null,
    quantity int not null,
    discount decimal(4,2) not null,
    profit decimal(10,2) not null,
    index idx_order_id (order_id),
    index idx_customer_id (customer_id),
    index idx_category (category),
    index idx_region (region),
    index idx_order_date (order_date)
);
 
create table returns (
    returned varchar(5) not null,
    order_id varchar(20) not null,
    index idx_ret_order_id (order_id)
);
 
create table people (
    person varchar(100) not null,
    region varchar(20) not null
);

select * from returns;
select * from people;
select * from orders;

-- 1. what is our overall business performance at a glance?

select
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit,
    count(distinct order_id) as total_orders,
    round(sum(profit) / sum(sales) * 100, 2) as overall_profit_margin_pct
from orders;

-- 2. which product category drives the most sales and profit?

select
    category,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit,
    round(sum(profit) / sum(sales) * 100, 2) as profit_margin_pct
from orders
group by category
order by total_sales desc;

-- 3. which 10 states generate the highest sales?

select
    state,
    round(sum(sales), 2) as total_sales,
    count(distinct order_id) as orders
from orders
group by state
order by total_sales desc
limit 10;
 
-- 4. how does shipping mode affect order volume and discount behavior?

select
    ship_mode,
    count(distinct order_id) as total_orders,
    round(avg(discount) * 100, 2) as avg_discount_pct,
    round(avg(datediff(ship_date, order_date)), 1) as avg_days_to_ship
from orders
group by ship_mode
order by total_orders desc;
 

-- 5. how do the three customer segments compare on orders and sales?

select
    segment,
    count(distinct order_id) as total_orders,
    round(sum(sales), 2) as total_sales,
    round(avg(sales), 2) as avg_sale_value
from orders
group by segment
order by total_sales desc;

-- 6. who are our top 10 customers by total sales, and how much do they order on average each time?

select
    customer_id,
    customer_name,
    count(distinct order_id) as total_orders,
    round(sum(sales), 2) as total_sales,
    round(sum(sales) / count(distinct order_id), 2) as avg_order_value
from orders
group by customer_id, customer_name
order by total_sales desc
limit 10;
 
-- 7. what does the month-by-month sales trend look like across the years?

select
    date_format(order_date, '%Y-%m') as order_month,
    round(sum(sales), 2) as monthly_sales,
    round(sum(profit), 2) as monthly_profit
from orders
group by date_format(order_date, '%Y-%m')
order by order_month;
 
-- 8. which sub-category is the single most profitable one in each region?

select
    sp.region,
    sp.sub_category,
    sp.total_profit
from (
    select region, sub_category, round(sum(profit), 2) as total_profit
    from orders
    group by region, sub_category
) sp
inner join (
    select region, max(region_profit) as max_profit
    from (
        select region, sub_category, sum(profit) as region_profit
        from orders
        group by region, sub_category
    ) t
    group by region
) best on sp.region = best.region and sp.total_profit = best.max_profit
order by sp.region;
 
-- 9. what percentage of orders get returned in each category?

select
    o.category,
    count(distinct o.order_id) as total_orders,
    count(distinct r.order_id) as returned_orders,
    round(count(distinct r.order_id) * 100.0 / count(distinct o.order_id), 2) as return_rate_pct
from orders o
left join returns r on o.order_id = r.order_id
group by o.category
order by return_rate_pct desc;

-- 10. do heavily discounted orders (>20% off) actually hurt profit compared to orders with a smaller or no discount?

select
    case
        when discount > 0.20 then 'high discount (>20%)'
        else 'low/no discount (<=20%)'
    end as discount_group,
    count(distinct order_id) as total_orders,
    round(avg(profit), 2) as avg_profit_per_line,
    round(avg(sales), 2) as avg_sales_per_line
from orders
group by discount_group;
 