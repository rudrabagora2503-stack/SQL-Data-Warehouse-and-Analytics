-- Expected results apply only to the six supplied CSVs.
SELECT 'Customers' AS metric, COUNT(*) AS observed, 18484 AS expected FROM gold.dim_customers
UNION ALL SELECT 'Current products', COUNT(*), 295 FROM gold.dim_products
UNION ALL SELECT 'Sales lines', COUNT(*), 60398 FROM gold.fact_sales
UNION ALL SELECT 'Distinct orders', COUNT(DISTINCT order_number), 27659 FROM gold.fact_sales
UNION ALL SELECT 'Unknown dates', COUNT(*), 19 FROM gold.fact_sales WHERE order_date IS NULL
UNION ALL SELECT 'Missing categories', COUNT(*), 7 FROM gold.dim_products WHERE category IS NULL
UNION ALL SELECT 'Unmatched dimensions', COUNT(*), 0 FROM gold.fact_sales WHERE customer_key IS NULL OR product_key IS NULL
UNION ALL SELECT 'Sales after price rule', SUM(sales_amount), 29356250 FROM gold.fact_sales
UNION ALL SELECT 'Inconsistent sales', COUNT(*), 0 FROM gold.fact_sales
WHERE sales_amount IS NULL OR price IS NULL OR quantity IS NULL OR sales_amount <> price * quantity;

SELECT category_id, COUNT(*) AS missing_category_products
FROM gold.dim_products WHERE category IS NULL GROUP BY category_id;
