--changes overtime:
select
format(order_date,'yyyy-MM') as order_date,
sum(sales_amount) as total_sales,
count(distinct customer_key) as total_customers,
sum(quantity) as total_items
from gold.fact_sales
where order_date is not null
group by format(order_date,'yyyy-MM')
order by format(order_date,'yyyy-MM') asc


--total sales/year and running total of sales overtime
select
year,
total_sales,
sum(total_sales) over(order by year asc) as running_total_Sales,
avg(avg_price) over(order by year asc) as moving_avg
from
(
select 
datetrunc(YEAR,order_date) as year,
sum(sales_amount) as total_sales,
avg(cast(price as decimal(18,2))) as avg_price
from gold.fact_sales
where order_date is not null
group by datetrunc(YEAR,order_date)
)t



--yearly performance of product by comparing the sales to both avg sales and previous observed year's sales
;WITH yearly_product_sales as
(
select 
year(s.order_date) as year,
p.product_name,
sum(s.sales_amount) as total_sales
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
where order_date is not null
group by year(order_date), p.product_name
)

select year,
product_name,
total_sales,
avg(cast(total_sales as decimal(18,2))) over(partition by product_name) as avg_sales,
total_sales - avg(cast(total_sales as decimal(18,2))) over(partition by product_name) as diff_avg,
case 
when total_sales - avg(cast(total_sales as decimal(18,2))) over(partition by product_name)>0 then 'Above AVG'
when total_sales - avg(cast(total_sales as decimal(18,2))) over(partition by product_name)<0 then 'Below AVG'
else 'AVG'
end as avg_change,
lag(total_sales) over(partition by product_name order by year) as prev_sales ,
total_sales - lag(total_sales) over(partition by product_name order by year) as diff_prev,
case 
when total_sales - lag(total_sales) over(partition by product_name order by year)<0 then 'Decrease'
when total_sales - lag(total_sales) over(partition by product_name order by year)>0 then 'Increase'
when lag(total_sales) over(partition by product_name order by year) is null then 'No baseline'
else 'no change'
end as prev_change
from yearly_product_sales


--categories which contribute the most to the overall sales
;WITH category_sales as
(select 
p.category,
sum(s.sales_amount) as sales_per_category
from gold.fact_sales s
left join gold.dim_products p
on s.product_key=p.product_key
group by p.category)

select category,
sales_per_category,
sum(sales_per_category) over() as total_sales,
concat(round((cast(sales_per_category as float)/sum(sales_per_category) over()) * 100,2),'%') as perct_of_total
from category_sales


--segment products into cost ranges and count how many product fall in each range
;WITH cost_segment as
(
select 
product_key,
product_name,
cost,
case 
when cost<100 then 'below 100'
when cost between 100 and 500 then '100-500'
when cost between 501 and 1000 then '501-1000'
else 'above 1000'
end cost_range
from gold.dim_products
)
select 
cost_range,
count(product_key) as total_products
from cost_segment
group by cost_range
order by total_products desc


--group the customers into 3 segements,
--VIPs at 12 month of history and spent more than 5000,
--regular atleast 12 month of history and spent <=5000,
--new lifespane less than 12 months
--find total number of customers by each group
;WITH spending_segment as
(
select 
c.customer_key,
datediff(MONTH,min(s.order_date),max(s.order_date)) as lifespan,
sum(s.sales_amount) as sale_amt,
case 
	when datediff(MONTH,min(s.order_date),max(s.order_date))>=12 and sum(s.sales_amount)>5000 then 'VIPs'
	when datediff(MONTH,min(s.order_date),max(s.order_date))>=12 and sum(s.sales_amount)<=5000 then 'Regular'
	else 'New'
END spend_segment
from gold.fact_sales s
left join gold.dim_customers c
on s.customer_key=c.customer_key
group by c.customer_key
)
select
spend_segment,
count(customer_key) as total_customers
from spending_segment
group by spend_segment
