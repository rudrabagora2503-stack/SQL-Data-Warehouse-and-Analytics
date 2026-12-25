-- Bronze and Silver diagnostics. Run after both loads in the warehouse database.
-- Read-only. Bronze shows source issues. Investigate unexpected Silver rows.

-- 1. Check product IDs at both stages, including isolated NULLs.
WITH ids AS (
    SELECT 'Bronze' AS layer, prd_id FROM bronze.crm_prd_info
    UNION ALL
    SELECT 'Silver', prd_id FROM silver.crm_prd_info
)
SELECT layer, prd_id, COUNT(*) AS occurrences
FROM ids GROUP BY layer, prd_id
HAVING prd_id IS NULL OR COUNT(*) > 1;

-- 2. Compare source ranges with rebuilt history. NULL end = current product.
SELECT 'Bronze' AS layer, prd_id, prd_start_dt, prd_end_dt
FROM bronze.crm_prd_info WHERE prd_end_dt < prd_start_dt OR prd_start_dt IS NULL
UNION ALL
SELECT 'Silver', prd_id, prd_start_dt, prd_end_dt
FROM silver.crm_prd_info WHERE prd_end_dt < prd_start_dt OR prd_start_dt IS NULL;

-- 3. Only Bronze stores integer YYYYMMDD values.
SELECT s.sls_ord, s.sls_prd_key, d.field_name, d.raw_date
FROM bronze.crm_sales_details AS s
CROSS APPLY (VALUES ('order',s.sls_order_dt), ('ship',s.sls_ship_dt),
                    ('due',s.sls_due_dt)) AS d(field_name,raw_date)
WHERE LEN(CONVERT(varchar(11),d.raw_date)) <> 8
   OR TRY_CONVERT(date,CONVERT(varchar(11),d.raw_date),112) IS NULL;

-- Silver dates are typed. The sample retains 19 rows with missing order dates.
SELECT sls_ord, sls_prd_key, sls_order_dt, sls_ship_dt, sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL OR sls_ship_dt IS NULL OR sls_due_dt IS NULL
   OR sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt;

-- 4. Reconcile line amounts without changing data.
SELECT sls_ord, sls_prd_key, sls_sales, sls_quantity, sls_price,
       CAST(sls_price AS bigint) * sls_quantity AS expected_sales
FROM silver.crm_sales_details
WHERE sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
   OR sls_sales <= 0 OR sls_price <= 0 OR sls_quantity <= 0
   OR sls_sales <> CAST(sls_price AS bigint) * sls_quantity;

-- 5. Future birth dates and nonstandard gender labels.
SELECT c_id, b_date, gen FROM silver.erp_cust_az12
WHERE b_date > CAST(GETDATE() AS date) OR gen IS NULL
   OR gen COLLATE Latin1_General_100_BIN2 NOT IN ('Female','Male','n/a')
   OR DATALENGTH(gen) <> DATALENGTH(TRIM(gen));

-- 6. Compare distinct customer identifiers in both directions.
WITH crm AS (SELECT DISTINCT cst_key FROM silver.crm_cust_info),
     erp AS (SELECT DISTINCT c_id FROM silver.erp_loc_a101)
SELECT crm.cst_key, erp.c_id
FROM crm FULL OUTER JOIN erp ON crm.cst_key = erp.c_id
WHERE crm.cst_key IS NULL OR erp.c_id IS NULL;

-- 7. Flag leftover country codes and spaces, including trailing spaces.
SELECT c_id, cntry FROM silver.erp_loc_a101
WHERE cntry IS NULL OR TRIM(cntry) IN ('','DE','US','USA')
   OR DATALENGTH(cntry) <> DATALENGTH(TRIM(cntry))
   OR cntry COLLATE Latin1_General_100_BIN2 = 'UNITED STATES';

SELECT cst_id FROM silver.crm_cust_info
WHERE DATALENGTH(cst_firstname) <> DATALENGTH(TRIM(cst_firstname))
   OR DATALENGTH(cst_lastname) <> DATALENGTH(TRIM(cst_lastname));
