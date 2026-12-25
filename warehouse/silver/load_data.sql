/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to 
    populate the 'silver' schema tables from the 'bronze' schema.
    Actions Performed:
        - Truncates Silver tables.
        - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:
    None.
    This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
===============================================================================
*/


create or alter procedure silver.load_silver as 
begin
----------------------------------------------------------------------------
declare @start_time datetime, @end_time datetime,@batch_start_time datetime, @batch_end_time datetime;
set @batch_start_time=getdate()
SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
    print '--------------------------------------------';
	print 'Loading CRM Tables';
	print '--------------------------------------------';
	
    set @start_time=GETDATE()
    truncate table silver.crm_cust_info;
    print 'Inserting data into cust_info:';
    insert into silver.crm_cust_info(
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
    )
    select 
        cst_id,
        cst_key,
        trim(cst_firstname) as cst_firstname,
        trim(cst_lastname) as cst_lastname,
        case 
            when upper(trim(cst_marital_status)) = 'M' then 'Married'
            when upper(trim(cst_marital_status)) = 'S' then 'Single'
            else 'n/a'
        end as cst_marital_status,
        case 
            when upper(trim(cst_gndr)) = 'M' then 'Male'
            when upper(trim(cst_gndr)) = 'F' then 'Female'
            else 'n/a'
        end as cst_gndr,
        cst_create_date
    from (
        select *,
            ROW_NUMBER() over(partition by cst_id order by cst_create_date desc, cst_key, cst_lastname, cst_firstname, cst_gndr, cst_marital_status) as flag_last
        from bronze.crm_cust_info
        where cst_id is not null
    ) t 
    where flag_last = 1;
    set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'
--------------------------------------------------------------------------------------------------------------
    set @start_time=getdate()
    truncate table silver.crm_prd_info;
    print 'Inserting data into prd_info:';
    insert into silver.crm_prd_info (
        prd_id,
        cat_id,
        prd_key,
        prd_nm,
        prd_cost,
        prd_line,
        prd_start_dt,
        prd_end_dt
    )
    select 
        prd_id,
        replace(substring(prd_key,1,5),'-','_') as cat_id,
        substring(prd_key,7,len(prd_key)) as prd_key,
        prd_nm,
        coalesce(prd_cost,0) as prd_cost,
        case 
            when upper(prd_line) = 'R' then 'Road'
            when upper(prd_line) = 'T' then 'Touring'
            when upper(prd_line) = 'M' then 'Mountain'
            when upper(prd_line) = 'S' then 'Other sales'
            else 'n/a'
        end as prd_line,
        cast(prd_start_dt as date) as prd_start_dt,
        cast(lead(prd_start_dt) over(partition by prd_key order by prd_start_dt) - 1 as date) as prd_end_dt
    from bronze.crm_prd_info;
    set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'
    
------------------------------------------------------------------------------------------------------------
    set @start_time=getdate()
    truncate table silver.crm_sales_details;
    print 'Inserting data into sales_details:';
    insert into silver.crm_sales_details(
        sls_ord,
        sls_prd_key,
        sls_cust_id,
        sls_order_dt,
        sls_ship_dt,
        sls_due_dt,
        sls_sales,
        sls_quantity,
        sls_price
    )
    select 
        sls_ord,
        sls_prd_key,
        sls_cust_id,
        case 
            when sls_order_dt = 0 or len(sls_order_dt) != 8 then null
            else try_convert(date,convert(varchar(11),sls_order_dt),112)
        end as sls_order_dt,
        case 
            when sls_ship_dt = 0 or len(sls_ship_dt) != 8 then null
            else try_convert(date,convert(varchar(11),sls_ship_dt),112)
        end as sls_ship_dt,
        case 
            when sls_due_dt = 0 or len(sls_due_dt) != 8 then null
            else try_convert(date,convert(varchar(11),sls_due_dt),112)
        end as sls_due_dt,
        case 
            when nullif(sls_price,0) is not null 
            then abs(sls_price) * abs(sls_quantity)
            else sls_sales
        end as sls_sales,
        sls_quantity,
        case 
            when nullif(sls_price,0) is null
                then abs(sls_sales) / nullif(sls_quantity,0)
            else abs(sls_price)
        end as sls_price
    from bronze.crm_sales_details;
    set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'
--------------------------------------------------------------------------------------------------------------
    
    print '=============================================';
	print 'Loading ERP Tables';
	print '=============================================';

    set @start_time=getdate()
    truncate table silver.erp_cust_az12;
    print 'Inserting data into silver.erp_cust_az12:';
    insert into silver.erp_cust_az12 (c_id, b_date, gen)
    select
        case 
            when c_id like 'NAS%' then SUBSTRING(c_id,4,len(c_id))
            else c_id
        end as c_id,
        case 
            when b_date > GETDATE() then null
            else b_date
        end as b_date,
        case 
            when upper(trim(gen)) in ('F','FEMALE') then 'Female'
            when upper(trim(gen)) in ('M','MALE') then 'Male'	
        else 'n/a'
    end as gen
from bronze.erp_cust_az12;
set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

-------------------------------------------------------------------------------------------------------
    set @start_time=getdate()
    truncate table silver.erp_loc_a101;
    print 'loading silver.erp_loc_a101:';
    insert into silver.erp_loc_a101(c_id, cntry)
    select 
        replace(c_id,'-','') as c_id,
        case 
            when trim(cntry) = 'DE' then 'Germany'
            when trim(cntry) in ('US', 'USA', 'UNITED STATES') then 'United States'
            when trim(cntry) = '' or cntry is null then 'n/a'
            else trim(cntry)
        end as cntry
    from bronze.erp_loc_a101;
    set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'
    -------------------------------------------------------------------------------------------------------
    
    set @start_time=getdate()
    truncate table silver.erp_px_cat_g1v2;
    print 'loading silver.erp_px_cat_g1v2:';
    insert into silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
    select 
        id,
        cat,
        subcat,
        maintenance
    from bronze.erp_px_cat_g1v2;
    set @end_time=GETDATE()
    print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

    set @batch_end_time=getdate()
	print '================================================'
	print 'Load duration of whole silver layer = ' + cast(datediff(second,@batch_start_time,@batch_end_time) as varchar) + 'sec'
	print '================================================'
    COMMIT TRANSACTION;
    END TRY
	BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
