/*
Stored Procedure: Load Bronze Layer (Source > Bronze)
=
Script Purpose:
This stored procedure loads data into the 'bronze' schema from external CSV files.
It performs the following actions:
Truncates the bronze tables before loading data.
Uses the BULK INSERT command to load data from csv Files to bronze tables.
Parameters:
None.
This stored procedure does not accept any parameters or return any values.
Usage Example:
EXEC bronze.load_data
*/
create or alter procedure bronze.load_data as
begin
	declare @start_time datetime, @end_time datetime,@batch_start_time datetime, @batch_end_time datetime;
	set @batch_start_time=getdate()
	SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
	print '============================================';
	print 'Loading Bronze Layer';
	print '============================================';


	print '--------------------------------------------';
	print 'Loading CRM Tables';
	print '--------------------------------------------';
	set @start_time=getdate()
	print '>>Truncating bronze.crm_cust_info';
	truncate table bronze.crm_cust_info;
	print '>>inserting data into bronze.crm_cust_info';
	bulk insert bronze.crm_cust_info
	from 'C:\warehouse\datasets\source_crm\cust_info.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

	set @start_time=getdate()
	print '>>Truncating bronze.crm_prd_info';
	truncate table bronze.crm_prd_info;
	print '>>inserting data into bronze.crm_prd_info';
	bulk insert bronze.crm_prd_info
	from 'C:\warehouse\datasets\source_crm\prd_info.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

	set @start_time=getdate()
	print '>>Truncating bronze.crm_sales_details';
	truncate table bronze.crm_sales_details;
	print '>>inserting data into bronze.crm_sales_details';
	bulk insert bronze.crm_sales_details
	from 'C:\warehouse\datasets\source_crm\sales_details.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

	print '--------------------------------------------';
	print 'Loading ERP Tables';
	print '--------------------------------------------';

	set @start_time=getdate()
	print '>>Truncating bronze.erp_cust_az12';
	truncate table bronze.erp_cust_az12;
	print '>>inserting data into bronze.erp_cust_az12';
	
	bulk insert bronze.erp_cust_az12
	from 'C:\warehouse\datasets\source_erp\CUST_AZ12.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'

	set @start_time=getdate()
	print '>>Truncating bronze.erp_loc_a101';
	truncate table bronze.erp_loc_a101;
	print '>>inserting data into bronze.erp_loc_a101';
	
	bulk insert bronze.erp_loc_a101	
	from 'C:\warehouse\datasets\source_erp\LOC_A101.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'


	set @start_time=getdate()
	print '>>Truncating bronze.erp_px_cat_g1v2';
	truncate table bronze.erp_px_cat_g1v2;
	print '>>inserting data into bronze.erp_px_cat_g1v2';
	bulk insert bronze.erp_px_cat_g1v2
	from 'C:\warehouse\datasets\source_erp\PX_CAT_G1V2.csv'
	with(
	firstrow=2, CODEPAGE='65001', MAXERRORS=0,
	fieldterminator = ',',
	tablock
	)
	set @end_time=getdate()
	print 'Load duration = ' + cast(datediff(second,@start_time,@end_time) as varchar) + 'sec'
	print '-------------------------------'
	set @batch_end_time=getdate()
	print '================================================'
	print 'Load duration of whole bronze layer = ' + cast(datediff(second,@batch_start_time,@batch_end_time) as varchar) + 'sec'
	print '================================================'

	COMMIT TRANSACTION;
    END TRY
	BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
