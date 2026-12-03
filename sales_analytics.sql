USE sales_analytics;

SHOW TABLES;

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sales', COUNT(*) FROM sales;

-- Inspect the columns and data types in each table
DESCRIBE customers;
DESCRIBE products;
DESCRIBE sales;


-- PART 01 : CLEANING DATA


-- Count missing values in important customer columns
SELECT
    SUM(customer_name IS NULL) AS missing_name,
    SUM(gender IS NULL) AS missing_gender,
    SUM(age IS NULL) AS missing_age,
    SUM(country IS NULL) AS missing_country,
    SUM(signup_date IS NULL) AS missing_signup_date
FROM customers;

-- Count missing values in important product columns
SELECT
    SUM(supplier IS NULL) AS missing_supplier,
    SUM(stock_qty IS NULL) AS missing_stock
FROM products;

-- Count missing values in important sales columns
SELECT
    SUM(ship_date IS NULL) AS missing_ship_date,
    SUM(region IS NULL) AS missing_region,
    SUM(ship_mode IS NULL) AS missing_ship_mode,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(discount IS NULL) AS missing_discount
FROM sales;


-- Fill missing descriptive values and show their remaining NULL counts
USE sales_analytics;

SET SQL_SAFE_UPDATES = 0;

UPDATE customers
SET gender = 'Unknown'
WHERE gender IS NULL;

UPDATE customers
SET country = 'Unknown'
WHERE country IS NULL;

UPDATE products
SET supplier = 'Unknown'
WHERE supplier IS NULL;

UPDATE sales
SET region = 'Unknown'
WHERE region IS NULL;

UPDATE sales
SET ship_mode = 'Unknown'
WHERE ship_mode IS NULL;

SET SQL_SAFE_UPDATES = 1;

SELECT 'customers' AS table_name, 'gender' AS column_name,
       SUM(gender IS NULL) AS missing_count
FROM customers
UNION ALL
SELECT 'customers', 'country', SUM(country IS NULL)
FROM customers
UNION ALL
SELECT 'products', 'supplier', SUM(supplier IS NULL)
FROM products
UNION ALL
SELECT 'sales', 'region', SUM(region IS NULL)
FROM sales
UNION ALL
SELECT 'sales', 'ship_mode', SUM(ship_mode IS NULL)
FROM sales;

-- Check for repeated customer IDs and product IDs
SELECT 'customers' AS check_name, COUNT(*) AS duplicate_groups
FROM (
    SELECT customer_id
    FROM customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS duplicate_customers

UNION ALL

SELECT 'products', COUNT(*)
FROM (
    SELECT product_id
    FROM products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS duplicate_products;

-- Find sales rows with no matching customer or product
SELECT
    SUM(c.customer_id IS NULL) AS sales_without_customer,
    SUM(p.product_id IS NULL) AS sales_without_product
FROM sales AS s
LEFT JOIN customers AS c ON s.customer_id = c.customer_id
LEFT JOIN products AS p ON s.product_id = p.product_id;

-- Count fully duplicated sales rows without deleting them
SELECT
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(duplicate_count - 1), 0) AS extra_duplicate_rows
FROM (
    SELECT COUNT(*) AS duplicate_count
    FROM sales
    GROUP BY
        order_id, customer_id, product_id, order_date, ship_date,
        region, ship_mode, quantity, unit_price, discount, sales_amount
    HAVING COUNT(*) > 1
) AS duplicated_sales;

-- Create a deduplicated sales copy and compare row counts
USE sales_analytics;

CREATE TABLE sales_deduplicated LIKE sales;

INSERT INTO sales_deduplicated
SELECT DISTINCT *
FROM sales;

SELECT
    (SELECT COUNT(*) FROM sales) AS original_rows,
    (SELECT COUNT(*) FROM sales_deduplicated) AS deduplicated_rows;
    
-- Replace sales with the deduplicated copy and keep the original as a backup
USE sales_analytics;

RENAME TABLE
    sales TO sales_backup,
    sales_deduplicated TO sales;

-- Verify the cleaned sales row count
SELECT COUNT(*) AS cleaned_sales_rows
FROM sales;

-- Count remaining NULL values across all nullable columns
SELECT 'customers' AS table_name, 'gender' AS column_name,
       SUM(gender IS NULL) AS missing_count FROM customers
UNION ALL
SELECT 'customers', 'age', SUM(age IS NULL) FROM customers
UNION ALL
SELECT 'customers', 'email', SUM(email IS NULL) FROM customers
UNION ALL
SELECT 'customers', 'phone', SUM(phone IS NULL) FROM customers
UNION ALL
SELECT 'customers', 'city', SUM(city IS NULL) FROM customers
UNION ALL
SELECT 'customers', 'country', SUM(country IS NULL) FROM customers
UNION ALL
SELECT 'products', 'supplier', SUM(supplier IS NULL) FROM products
UNION ALL
SELECT 'products', 'stock_qty', SUM(stock_qty IS NULL) FROM products
UNION ALL
SELECT 'sales', 'ship_date', SUM(ship_date IS NULL) FROM sales
UNION ALL
SELECT 'sales', 'region', SUM(region IS NULL) FROM sales
UNION ALL
SELECT 'sales', 'ship_mode', SUM(ship_mode IS NULL) FROM sales
UNION ALL
SELECT 'sales', 'quantity', SUM(quantity IS NULL) FROM sales
UNION ALL
SELECT 'sales', 'discount', SUM(discount IS NULL) FROM sales;

-- Replace missing customer cities with "Unknown" and verify
USE sales_analytics;

SET SQL_SAFE_UPDATES = 0;

UPDATE customers
SET city = 'Unknown'
WHERE city IS NULL;

SET SQL_SAFE_UPDATES = 1;

SELECT SUM(city IS NULL) AS missing_city
FROM customers;

-- Check for invalid values and inconsistent sales amounts
SELECT 'customer_age_out_of_range' AS check_name, COUNT(*) AS issue_count
FROM customers
WHERE age IS NOT NULL AND (age < 0 OR age > 120)

UNION ALL

SELECT 'negative_product_stock', COUNT(*)
FROM products
WHERE stock_qty IS NOT NULL AND stock_qty < 0

UNION ALL

SELECT 'non_positive_quantity', COUNT(*)
FROM sales
WHERE quantity IS NOT NULL AND quantity <= 0

UNION ALL

SELECT 'non_positive_unit_price', COUNT(*)
FROM sales
WHERE unit_price <= 0

UNION ALL

SELECT 'discount_out_of_range', COUNT(*)
FROM sales
WHERE discount IS NOT NULL AND (discount < 0 OR discount > 1)

UNION ALL

SELECT 'ship_date_before_order_date', COUNT(*)
FROM sales
WHERE ship_date IS NOT NULL AND ship_date < order_date

UNION ALL

SELECT 'sales_amount_mismatch', COUNT(*)
FROM sales
WHERE quantity IS NOT NULL
  AND discount IS NOT NULL
  AND ABS(sales_amount - ROUND(quantity * unit_price * (1 - discount), 2)) > 0.01;
  
  
  -- PART 02 : Exploratory Data Analysis (EDA)
  
USE sales_analytics;

-- Q1: What is the total revenue?
SELECT
    1 AS question_no,
    'What is the total revenue?' AS question,
    FORMAT(SUM(sales_amount), 2) AS answer
FROM sales

UNION ALL

-- Q2: How many distinct orders were placed?
SELECT
    2,
    'How many distinct orders were placed?',
    FORMAT(COUNT(DISTINCT order_id), 0)
FROM sales

UNION ALL

-- Q3: How many distinct customers made purchases?
SELECT
    3,
    'How many distinct customers made purchases?',
    FORMAT(COUNT(DISTINCT customer_id), 0)
FROM sales

UNION ALL

-- Q4: Which region generated the highest revenue?
SELECT
    4,
    'Which region generated the highest revenue?',
    (
        SELECT CONCAT(region, ' (', FORMAT(total_revenue, 2), ')')
        FROM (
            SELECT region, SUM(sales_amount) AS total_revenue
            FROM sales
            GROUP BY region
            ORDER BY total_revenue DESC
            LIMIT 1
        ) AS ranked_regions
    )

UNION ALL

-- Q5: Which product category generated the highest revenue?
SELECT
    5,
    'Which product category generated the highest revenue?',
    (
        SELECT CONCAT(category, ' (', FORMAT(total_revenue, 2), ')')
        FROM (
            SELECT p.category, SUM(s.sales_amount) AS total_revenue
            FROM sales AS s
            JOIN products AS p ON s.product_id = p.product_id
            GROUP BY p.category
            ORDER BY total_revenue DESC
            LIMIT 1
        ) AS ranked_categories
    )

UNION ALL

-- Q6: Which customer generated the highest revenue?
SELECT
    6,
    'Which customer generated the highest revenue?',
    (
        SELECT CONCAT(customer_name, ' (', FORMAT(total_revenue, 2), ')')
        FROM (
            SELECT c.customer_name, SUM(s.sales_amount) AS total_revenue
            FROM sales AS s
            JOIN customers AS c ON s.customer_id = c.customer_id
            GROUP BY c.customer_id, c.customer_name
            ORDER BY total_revenue DESC
            LIMIT 1
        ) AS ranked_customers
    )

UNION ALL

-- Q7: Which product had the highest total quantity sold?
SELECT
    7,
    'Which product had the highest total quantity sold?',
    (
        SELECT CONCAT(product_name, ' (', FORMAT(total_quantity, 0), ' units)')
        FROM (
            SELECT p.product_name, SUM(s.quantity) AS total_quantity
            FROM sales AS s
            JOIN products AS p ON s.product_id = p.product_id
            GROUP BY p.product_id, p.product_name
            ORDER BY total_quantity DESC
            LIMIT 1
        ) AS ranked_products
    )

UNION ALL

-- Q8: Which month generated the highest revenue?
SELECT
    8,
    'Which month generated the highest revenue?',
    (
        SELECT CONCAT(sales_month, ' (', FORMAT(total_revenue, 2), ')')
        FROM (
            SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
                   SUM(sales_amount) AS total_revenue
            FROM sales
            GROUP BY DATE_FORMAT(order_date, '%Y-%m')
            ORDER BY total_revenue DESC
            LIMIT 1
        ) AS ranked_months
    )

UNION ALL

-- Q9: What was the average revenue per distinct order?
SELECT
    9,
    'What was the average revenue per distinct order?',
    FORMAT(
        (SELECT SUM(sales_amount) FROM sales) /
        NULLIF((SELECT COUNT(DISTINCT order_id) FROM sales), 0),
        2
    )

UNION ALL

-- Q10: Which shipping mode was used for the most distinct orders?
SELECT
    10,
    'Which shipping mode was used for the most distinct orders?',
    (
        SELECT CONCAT(ship_mode, ' (', FORMAT(order_count, 0), ' orders)')
        FROM (
            SELECT ship_mode, COUNT(DISTINCT order_id) AS order_count
            FROM sales
            GROUP BY ship_mode
            ORDER BY order_count DESC
            LIMIT 1
        ) AS ranked_shipping_modes
    );