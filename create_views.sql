/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/



--------------------create dim_customer--------------
GO
CREATE OR ALTER VIEW gold.dim_customers as
select 
ROW_NUMBER() over(order by cst_id) as customer_key, 
ci.cst_id as customer_id,
ci.cst_key as customer_number,
ci.cst_firstname as first_name,
ci.cst_lastname as last_name,
la.cntry as country,
ci.cst_marital_status as marital_status,
case 
when ci.cst_gndr != 'n/a' then ci.cst_gndr
else coalesce(ca.gen,'n/a')
end as gender,
ca.b_date as birthdate,
ci.cst_create_date as create_date
 
from silver.crm_cust_info ci
left join silver.erp_cust_az12 ca
on ci.cst_key=ca.c_id
left join silver.erp_loc_a101 la
on ci.cst_key=la.c_id
;
--------------------create dim_products--------------
GO
CREATE OR ALTER VIEW gold.dim_products as
select
ROW_NUMBER() over(order by prd_start_dt,prd_key) as product_key,
prd_id as product_id,
cat_id as category_id,
prd_key as product_number,
prd_nm as product_name,
pc.cat as category,
pc.subcat as subcategory,
pc.maintenance,
prd_cost as cost,
prd_line as product_line,
prd_start_dt as start_date
from silver.crm_prd_info pn ----filter out all the historical data
left join silver.erp_px_cat_g1v2 pc
on pn.cat_id=pc.id
where prd_end_dt is null
;
--------------------create fact_sales--------------
GO
CREATE OR ALTER VIEW gold.fact_sales as
select
sls_ord as order_number,
pr.product_key,
cu.customer_key,
sls_order_dt as order_date,
sls_ship_dt as shipping_date,
sls_due_dt as due_date,
sls_sales as sales_amount,
sls_quantity as quantity,
sls_price as price
from silver.crm_sales_details sa
left join gold.dim_products pr
on sa.sls_prd_key=pr.product_number
left join gold.dim_customers cu
on sa.sls_cust_id=cu.customer_id
;
GO
