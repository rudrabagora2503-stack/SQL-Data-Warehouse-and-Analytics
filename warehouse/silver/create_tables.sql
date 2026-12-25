/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables
    if they already exist.
    Run this script to re-define the DDL structure of 'silver' Tables
===============================================================================
*/
if OBJECT_ID('silver.crm_cust_info','U') is not null
	drop table silver.crm_cust_info;

CREATE TABLE silver.crm_cust_info(
	cst_id int,
	cst_key varchar(50),
	cst_firstname nvarchar(50),
	cst_lastname nvarchar(50),
	cst_marital_status varchar(20),
	cst_gndr varchar(30),
	cst_create_date [date]
);

if OBJECT_ID('silver.crm_prd_info','U') is not null
	drop table silver.crm_prd_info;

CREATE TABLE silver.crm_prd_info(
	prd_id int ,
	cat_id varchar(50),
	prd_key varchar(50),
	prd_nm varchar(50) ,
	prd_cost int,
	prd_line varchar(50),
	prd_start_dt date,
	prd_end_dt date 
);

if OBJECT_ID('silver.crm_sales_details','U') is not null
	drop table silver.crm_sales_details;

CREATE TABLE silver.crm_sales_details(
	sls_ord varchar(50),
	sls_prd_key varchar(50),
	sls_cust_id int,
	sls_order_dt date,
	sls_ship_dt date,
	sls_due_dt date,
	sls_sales int,
	sls_quantity int,
	sls_price int
);

if OBJECT_ID('silver.erp_cust_az12','U') is not null
	drop table silver.erp_cust_az12;

CREATE TABLE silver.erp_cust_az12(
	c_id varchar(50),
	b_date date,
	gen varchar(50)
);

if OBJECT_ID('silver.erp_loc_a101','U') is not null
	drop table silver.erp_loc_a101;

CREATE TABLE silver.erp_loc_a101(
	c_id varchar(50),
	cntry varchar(50)
);

if OBJECT_ID('silver.erp_px_cat_g1v2','U') is not null
	drop table silver.erp_px_cat_g1v2;

CREATE TABLE silver.erp_px_cat_g1v2(
	id varchar(50),
	cat varchar(50),
	subcat varchar(50),
	maintenance varchar(50)
);
