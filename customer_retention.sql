CREATE DATABASE customer_retention;

USE customer_retention;

-- Create customer database with personal and subscription details
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id VARCHAR(50) UNIQUE,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    company VARCHAR(150),
    city VARCHAR(100),
    country VARCHAR(100),
    phone1 VARCHAR(30),
    phone2 VARCHAR(30),
    email VARCHAR(100),
    subscription_date DATE,
    website VARCHAR(200)
);

-- Create product catalog with pricing, stock, and availability info
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150),
    description TEXT,
    brand VARCHAR(100),
    category VARCHAR(100),
    price DECIMAL(10,2),
    currency VARCHAR(10),
    stock INT,
    ean VARCHAR(20),
    color VARCHAR(50),
    size VARCHAR(50),
    availability VARCHAR(30),
    internal_id INT
);

-- Count total customers and products (basic dataset size check)
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;

-- Check for missing emails (important for customer communication)
SELECT * FROM customers WHERE email IS NULL;
-- Check for missing price and stock values in products
SELECT * FROM products WHERE price IS NULL AND stock IS NULL;

-- Make all cities/countries consistent (avoid usa vs USA vs United States):
UPDATE customers SET country = UPPER(country);

SET SQL_SAFE_UPDATES = 0;
SET SQL_SAFE_UPDATES =1;

-- Trim extra spaces:
UPDATE customers SET first_name = TRIM(first_name), last_name = TRIM(last_name);

-- Identify which countries have the highest number of customers.
-- This helps understand geographic distribution and spot key markets for expansion.
SELECT country, count(*) AS country_count
FROM customers
GROUP BY country
ORDER BY country_count DESC;

-- Identify product categories with the highest stock levels to assess inventory distribution
SELECT category, SUM(stock) AS stk_count
FROM products
GROUP  BY category
ORDER BY stk_count DESC;

-- Create raw sales table to capture transactions before cleaning
CREATE TABLE sales_raw (
  order_id INT PRIMARY KEY,
  order_date DATE,
  customer_id INT,
  product VARCHAR(100),
  units_sold INT,
  price DECIMAL(10,2),
  revenue DECIMAL(12,2)
);

-- Create cleaned orders table from raw sales data
CREATE TABLE orders AS
SELECT 
order_id,
STR_TO_DATE(order_date, '%Y-%m-%d') AS order_date,
customer_id,
product,
units_sold,
price,
revenue FROM sales_raw;

-- Check for duplicate orders to ensure data quality
SELECT order_id, COUNT(*) 
FROM orders 
GROUP BY order_id 
HAVING COUNT(*) > 1;

-- Validate missing values in key fields like order_date and customer_id
SELECT COUNT(*) FROM orders WHERE order_date IS NULL;
SELECT COUNT(*) FROM orders WHERE customer_id IS NULL;

SELECT*FROM orders;

-- Explore ranges for product price and units sold to spot anomalies
SELECT MAX(price), MIN(price), MAX(units_sold), MIN(units_sold) FROM orders;

-- Add month_year column for time-based trend analysis
ALTER TABLE orders ADD COLUMN month_year VARCHAR(8);
UPDATE orders
SET month_year = DATE_FORMAT(order_date,'%Y-%m');


SELECT SUM(revenue) FROM orders; -- Total revenue across all orders
SELECT COUNT(DISTINCT order_id) AS total_orders FROM orders; -- Total number of unique orders
SELECT COUNT(DISTINCT customer_id) AS Total_customers FROM orders; -- Total number of unique customers
SELECT SUM(revenue)/ COUNT(DISTINCT customer_id) AS avg_order_value FROM orders; -- Average revenue per customer

-- Identify top 5 products generating the most revenue (best sellers)
SELECT product, SUM(revenue) AS tot_rev
FROM orders
GROUP BY product
ORDER BY tot_rev DESC
LIMIT 5;

-- Analyze monthly revenue trends over time.
-- This helps track growth, identify seasonality, and monitor business performance.
SELECT month_year, SUM(revenue) as m_rev
FROM orders
GROUP BY month_year
ORDER BY month_year;

SELECT*FROM products;
SELECT*FROM customers;
SELECT*FROM orders;

-- Identify top 5 customers by revenue (high-value customers)
SELECT customer_id,SUM(revenue) AS tot_rev
FROM orders
GROUP BY customer_id
ORDER BY tot_rev DESC
LIMIT 5;

-- Find repeat buyers (customers who placed more than one order)
SELECT customer_id, COUNT(order_id) AS order_count
FROM orders
GROUP BY customer_id
HAVING order_count > 1
ORDER BY customer_id;

-- Identify top 5 products by units sold (high demand products)
SELECT product, SUM(units_sold) as tot_units
FROM orders
GROUP BY product
ORDER BY tot_units DESC
LIMIT 5;

-- Find customers who purchased multiple different products
SELECT customer_id,COUNT(DISTINCT product) AS product_count
FROM orders
GROUP BY customer_id
HAVING product_count > 1
ORDER BY product_count DESC;


