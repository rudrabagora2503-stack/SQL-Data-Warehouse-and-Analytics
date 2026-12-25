# SQL Data Warehouse and Analytics

A SQL Server project that combines six CRM and ERP files into a sales star schema. The same Gold views feed exploratory queries, time series comparisons, segmentation and two reports.

## Architecture

```mermaid
flowchart TD
  A[CRM customers, products and sales] --> C[Bronze raw tables]
  B[ERP customers, locations and categories] --> C
  C --> D[Silver cleaning and product history]
  D --> E[Gold customer dimension]
  D --> F[Gold product dimension]
  D --> G[Gold sales fact]
  E --> G
  F --> G
  G --> H[EDA and advanced analysis]
  G --> I[Customer and product reports]
```

## Inputs

The six CSVs match the [Data With Baraa SQL Data Warehouse Project sample datasets](https://github.com/DataWithBaraa/sql-data-warehouse-project/tree/aabd4928845a6a7c6f96de2e4b0832d6d2e07ab7/01_datasets). Download the two folders inside `01_datasets` and place them under `C:\warehouse\datasets` on the SQL Server host. Preserve the folder names and CRLF line endings. If a file lacks a final line break, append one CRLF before loading. Give the SQL Server service account read access.

| Folder | File | Source rows |
|---|---|---:|
| datasets/source_crm | cust_info.csv | 18,494 |
| datasets/source_crm | prd_info.csv | 397 |
| datasets/source_crm | sales_details.csv | 60,398 |
| datasets/source_erp | CUST_AZ12.csv | 18,484 |
| datasets/source_erp | LOC_A101.csv | 18,484 |
| datasets/source_erp | PX_CAT_G1V2.csv | 37 |

## Run in SQL Server Management Studio

Use SQL Server 2022 or later for DATETRUNC. Select a new, empty development database and use that same database for every step. The DDL drops existing staging tables. Each load truncates and reloads its own layer in a transaction. Run each procedure outside any enclosing transaction.

Create the schemas once in the empty database.

```sql
CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
```

1. Run [Bronze DDL](warehouse/bronze/create_tables.sql) and [Silver DDL](warehouse/silver/create_tables.sql).
2. In the [Bronze loader](warehouse/bronze/load_data.sql), if using another location, replace `C:\warehouse\datasets` with the server-side dataset directory in all six paths. Run that script and the [Silver loader](warehouse/silver/load_data.sql) to define both procedures.
3. Execute the commands below in order. Stop on errors. A successful Bronze refresh remains committed if Silver fails.

```sql
EXEC bronze.load_data;
EXEC silver.load_silver;
```

4. Run [Bronze and Silver diagnostics](tests/quality_checks.sql). The sample contains 200 raw product rows with end dates earlier than start dates. Silver recalculates end dates from the next version. Check for remaining reversed ranges and review missing order dates.
5. Run [Gold views](warehouse/gold/create_views.sql), then [Gold reconciliation](tests/gold_checks.sql). Compare observed values with the sample expectations.
6. Run [EDA](analytics/eda.sql), [advanced analysis](analytics/advanced_analysis.sql) and [report definitions](analytics/reports.sql). Inspect the outputs with the queries below.

```sql
SELECT TOP (20) * FROM gold.report_customers ORDER BY total_sales DESC;
SELECT TOP (20) * FROM gold.report_products ORDER BY total_sales DESC;
```

## Design and validation

- Silver keeps the latest customer record for each non-null ID. Four rows lack IDs and six additional rows repeat IDs. Gold exposes 18,484 customers and 295 current products. Product history stays in Silver. ROW_NUMBER keys can change when the dimensions are rebuilt.
- The sales fact has one row per sales line. The sample contains 60,398 lines across 27,659 orders. The source header sls_ord_num maps by position to sls_ord.
- The sample has positive quantities. The loader treats nonzero absolute unit price times quantity as the line amount, deriving missing prices from the line amount. Ten positive amounts disagree with that rule. Verify the pricing policy before using these totals for discounted sales or returns.
- Nineteen invalid order dates become NULL. Gold retains the sales lines. Date-based reports exclude them, so totals can differ. Seven pedal products have category code CO_PE without an ERP match. The left join preserves those products.
- Expected values come from profiling the CSVs. I ran the scripts locally in SQL Server. The analytics read the warehouse views directly, with no separate reset or prebuilt Gold CSVs.

## Author

[Rudra Bagora](https://github.com/rudrabagora2503-stack)  
**BS in Data Science and AI, IIT Jodhpur**
