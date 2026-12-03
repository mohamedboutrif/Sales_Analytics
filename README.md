# Sales Analytics SQL Project

**Data Cleaning and Exploratory Analysis with MySQL**  
**Author:** Mohamed Seddik Boutrif  
**Institution:** National Higher School of Statistics and Applied Economics  
**Specialization:** Statistics and Economic Foresight

## Project Overview

This project uses MySQL to clean and analyze a synthetic sales dataset. It covers data inspection, missing-value handling, duplicate removal, data quality validation, and business analysis across customer, product, and sales data.

## Objectives

- Inspect the structure and quality of the source data.
- Identify and handle missing values where appropriate.
- Detect and remove duplicate sales records.
- Check referential integrity and validate key business rules.
- Answer business questions about revenue, customers, products, and orders.

## Dataset

The project contains three related tables:

| Table | Rows loaded | Description |
|---|---:|---|
| `customers` | 1,000 | Customer profile and signup information |
| `products` | 116 | Product category, supplier, price, and stock information |
| `sales` | 3,260 | Order, shipping, quantity, discount, and sales information |

The `sales` table references customers through `customer_id` and products through `product_id`.

## Tools

- MySQL
- MySQL Workbench
- SQL: `SELECT`, aggregates, joins, `GROUP BY`, common table expressions, and window functions

## Data Cleaning and Validation

The data-cleaning workflow included:

1. Inspecting table schemas and row counts.
2. Counting missing values in relevant columns.
3. Replacing selected missing categorical values with an explicit `Unknown` label.
4. Checking sales records for customer or product references that do not exist in the related tables.
5. Identifying duplicate sales records and removing the extra copies.
6. Validating age, stock, quantity, prices, discounts, shipping dates, and calculated sales amounts.

After deduplication, the `sales` table contained **3,200 rows**. The duplicate check found **60 duplicate groups**, representing **60 extra rows removed**. Referential-integrity checks found no sales records without a matching customer or product. All listed business-rule validation checks returned zero issues.

Missing-value handling was applied selectively: fields that could not be reliably inferred were left null rather than filled with invented values.

## Business Questions and Results

| # | Business question | Result |
|---:|---|---|
| 1 | What is the total revenue? | 4,592,051.55 |
| 2 | How many distinct orders were placed? | 3,200 |
| 3 | How many distinct customers made purchases? | 945 |
| 4 | Which region generated the highest revenue? | Europe — 1,187,864.13 |
| 5 | Which product category generated the highest revenue? | Groceries — 969,346.08 |
| 6 | Which customer generated the highest revenue? | Stephanie Williams — 29,181.70 |
| 7 | Which product had the highest total quantity sold? | Olive Oil - Variant 2 — 241 units |
| 8 | Which month generated the highest revenue? | 2024-07 — 179,627.75 |
| 9 | What was the average revenue per distinct order? | 1,435.02 |
| 10 | Which shipping mode was used for the most distinct orders? | Standard Class — 1,642 orders |

## How to Reproduce

1. Create a MySQL schema named `sales_analytics`.
2. Import `Customers.csv`, `Products.csv`, and `Sales.csv` into tables named `customers`, `products`, and `sales`.
3. Confirm that the imported column names and data types match the SQL queries. The sales table should have a primary key or another unique row identifier before running delete statements.
4. Open the SQL scripts or query file included in this repository in MySQL Workbench.
5. Run the workflow in order: inspection, cleaning, validation, then business analysis.
6. Review each result grid in MySQL Workbench to confirm the outputs.

## Project Files

- `Customers.csv` — customer source data
- `Products.csv` — product source data
- `Sales.csv` — sales source data
- `Sales_Analytics_MySQL_Project_Report.pdf` — full project report
- `sales_analytics_project.sql` — SQL code for data inspection, cleaning, validation, and analysis

## Notes

The dataset is synthetic and intended for learning and portfolio demonstration. Revenue figures are shown in the dataset's numeric units because no currency was specified in the project results.
