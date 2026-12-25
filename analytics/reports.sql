/*create a report:
1. get get customer details such as name,age,transaction details
2. segment customers into (VIPs, Regular, New) and age groups
3. aggregate customer metrics:
	-total orders
	-total sales
	-total quantity purchased
	-total products
	-lifespan in months
4. calculate valuable KPIs:
	-month since last order,
	-avg. order value,
	-avg monthly spend */

CREATE OR ALTER VIEW gold.report_customers as
with base_query as
(
select
s.order_number,
s.product_key,
s.order_date,
s.sales_amount,
s.quantity,
c.customer_key,
c.customer_number,
concat(c.first_name,' ',c.last_name) as customer_name,
datediff(year,c.birthdate,getdate()) as age
from gold.fact_sales s
left join gold.dim_customers c
on s.customer_key=c.customer_key
left join gold.dim_products p
on s.product_key=p.product_key
where order_date is not null
),
customer_aggregation as
(
select
customer_key,
customer_number,
customer_name,
age,
count(distinct order_number) as total_orders,
sum(sales_amount) as total_sales,
sum(quantity) as total_items,
count(distinct product_key) as total_products,
datediff(MONTH,min(order_date),max(order_date)) as lifespan,
max(order_date) as last_order
from base_query
group by customer_key,
customer_number,
customer_name,
age
)
select 
customer_key,
customer_number,
customer_name,
age,
case 
	when age is null then 'Unknown'
when age < 20 then 'under 20'
	when age between 20 and 29 then '20-29'
	when age between 30 and 39 then '30-39'
	when age between 40 and 49 then '40-49'
	else '50 and above'
end as age_group,
case 
	when lifespan >= 12 and total_sales > 5000 then 'VIPs'
	when lifespan >= 12 and total_sales <= 5000 then 'Regular'
	else 'New'
END customer_segment,
datediff(month,last_order,getdate()) as recency,
total_orders,
total_sales,
total_items,
total_products,
lifespan,
--avg order value:
case when total_orders = 0 then 0
else cast(total_sales as decimal(19,2))/total_orders
end avg_order_value,
--avg monthly spend
case when lifespan = 0 then total_sales
else cast(total_sales as decimal(19,2))/lifespan
end as avg_monthly_spend
from customer_aggregation;
GO

CREATE OR ALTER VIEW gold.report_products as
with base_query as
(
select 
s.order_number,
s.order_date,
s.customer_key,
s.sales_amount,
s.quantity,
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
where order_date is not null
)
,product_aggregation as
(select 
product_key,
product_name,
category,
subcategory,
cost,
datediff(MONTH,min(order_date),max(order_date)) as lifespan,
max(order_date) as last_sale_date,
count(distinct order_number) as total_orders,
count(distinct customer_key) as total_customers,
sum(sales_amount) as total_sales,
sum(quantity) as total_items,
round(avg(cast(sales_amount as float) / nullif(quantity,0)),1) as avg_selling_price
from base_query
group by product_key,
product_name,
category,
subcategory,
cost
)
select 
product_key,
product_name,
category,
subcategory,
cost,
last_sale_date,
datediff(month,last_sale_date,getdate()) as recency,
case when total_sales>50000 then 'High Performer'
when total_sales>=10000 then 'Mid Range'
else 'Low Performer'
end as product_segment,
lifespan,
total_orders,
total_sales,
total_items,
total_customers,
avg_selling_price,
--avg. order revenue
case when total_orders=0 then 0
else cast(total_sales as decimal(19,2))/total_orders
end as avg_order_revenue,

--avg. monthly revenue
case when lifespan=0 then total_sales
else cast(total_sales as decimal(19,2))/lifespan
end as avg_monthly_sales
from product_aggregation;
GO
