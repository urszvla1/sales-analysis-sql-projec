/*
Post-ETL Validation Checks
*/

--Entity count - source table vs. destination tables
SELECT
(SELECT COUNT(DISTINCT customer_id) FROM staging_sales) AS staging_customers,
(SELECT COUNT(DISTINCT customer_id) FROM customers) AS customers_table,
(SELECT COUNT(DISTINCT product_id) FROM staging_sales) AS staging_products,
(SELECT COUNT(DISTINCT product_id) FROM products) AS products_table,
(SELECT COUNT(DISTINCT order_id) FROM staging_sales) AS staging_orders,
(SELECT COUNT(DISTINCT order_id) FROM orders) AS orders_table;

--Referential integrity
SELECT count(*)
FROM orders_items oi
LEFT JOIN orders o 
	ON oi.order_id = o.order_id
WHERE o.order_id is NULL;

SELECT count(*)
FROM orders_items oi
LEFT JOIN products p
	ON oi.product_id = p.product_id
WHERE p.product_id is NULL;

SELECT count(*)
FROM orders_items oi
LEFT JOIN orders o 
	ON oi.order_id = o.order_id
LEFT JOIN customers c
	ON o.customer_id = c.customer_id
WHERE c.customer_id is NULL;
--Post-ETL validation confirmed referential integrity between fact and dimension tables. No orphan records were detected.

-- Aggregates checks
SELECT
	'staging' AS source,
	COUNT(*) as row_count,
	SUM(sales) as total_sales,
	AVG(sales) as avg_sales,
	MIN(sales) as min_sales,
	MAX(sales) as max_sales
FROM staging_sales

UNION ALL

SELECT
	'orders_items' AS source,
	COUNT(*) as row_count,
	SUM(sales) as total_sales,
	AVG(sales) as avg_sales,
	MIN(sales) as min_sales,
	MAX(sales) as max_sales
FROM orders_items;
	
/*
Post-ETL validation confirmed that all records were loaded correctly.
Row counts and key sales metrics (SUM, AVG, MIN, MAX) are identical between the staging table and the fact table,
indicating no data loss or duplication during the ETL process.
*/



