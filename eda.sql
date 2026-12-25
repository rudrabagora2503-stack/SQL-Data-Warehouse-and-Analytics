--explore all countries.
select distinct country from gold.dim_customers 

--explore all categories in products
select distinct subcategory from gold.dim_products

--find the date of first and last orders
select 
min(order_date) as first_date,
max(order_date) as lastdate,
DATEDIFF(YEAR,min(order_date),max(order_date)) as yr_gap
from gold.fact_sales

--find youngest and oldest customer:
select
datediff(year,max(birthdate),GETDATE()) as youngest_customer,
datediff(year,min(birthdate),GETDATE()) as oldest_customer
from gold.dim_customers


--total products
select count(product_id)
from gold.dim_products

--total customers
select count(customer_id)
from gold.dim_customers

--total customers that has placed orders
select count(distinct customer_key)
from gold.fact_sales s


select 'total sales' as measure_name,sum(sales_amount) as measure_value from gold.fact_sales
union all
select 'items sold' as measure_name,sum(quantity) as measure_value from gold.fact_sales
union all
select 'avg_price' as measure_name,avg(cast(price as decimal(18,2))) as measure_value from gold.fact_sales
union all
select 'total orders' as measure_name,count(distinct order_number) as measure_value from gold.fact_sales
union all 
select 'total products' as measure_name,count(product_key) as measure_value from gold.dim_products
union all
select 'total customers' as measure_name,count(customer_id) as measure_value from gold.dim_customers
union all
select 'active customers' as measure_name,count(distinct customer_key) as measure_value from gold.fact_sales

--total customers by country:
select 
country,
count(customer_id) as total_customers
from gold.dim_customers
group by country
order by total_customers desc

--total customers by gender:
select
gender,
count(customer_id)as total_customers
from gold.dim_customers
group by gender
order by total_customers desc


--total products by category:
select 
category,
count(product_key) as total_products
from gold.dim_products
group by category
order by total_products desc

--avg. cost in each category:
select
category,
avg(cast(cost as decimal(18,2))) as avg_cost
from gold.dim_products
group by category
order by avg_cost desc

--total revenue for each category:
select 
p.category,
sum(s.sales_amount) as total_revenue
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
group by (p.category)
order by total_revenue desc

--total revenue by each customer
select 
c.customer_key,
c.first_name,
c.last_name,
sum(s.sales_amount) as total_revenue
from gold.fact_sales s
left join gold.dim_customers c
on s.customer_key=c.customer_key
group by c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc

--total items sold by each country:
select 
c.country,
sum(s.quantity) as total_items
from gold.fact_sales s 
left join gold.dim_customers c
on s.customer_key=c.customer_key
group by c.country
order by total_items desc

-- top 5 highest revenue generating products

select top 5
p.product_name,
sum(s.sales_amount) as total_revenue
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
group by (p.product_name)
order by total_revenue desc


-- top 5 lowest revenue generating products
select top 5
p.product_name,
sum(s.sales_amount) as total_revenue
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
group by (p.product_name)
order by total_revenue asc

-- top 10 customers that generated highest revenue:
select top 10
c.customer_key,
c.first_name,
c.last_name,
sum(s.sales_amount) as revenue
from gold.fact_sales s
left join gold.dim_customers c
on s.customer_key=c.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name
order by revenue desc


--3 customers with fewest orders:
select top 3
c.customer_key,
c.first_name,
c.last_name,
count(distinct s.order_number) as orders
from gold.fact_sales s
left join gold.dim_customers c
on s.customer_key=c.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by orders asc
