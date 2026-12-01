--Before table creation we do several data quality checks:

--1. Keys/IDs checks
--NULL/empty values checks

SELECT
	SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) as null_order_id,
	SUM(CASE WHEN TRIM(order_id)='' THEN 1 ELSE 0 END) as empty_order_id,
	SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) as null_product_id,
	SUM(CASE WHEN TRIM(product_id)='' THEN 1 ELSE 0 END) as empty_product_id,
	SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) as null_customer_id,
	SUM(CASE WHEN TRIM(customer_id)='' THEN 1 ELSE 0 END) as empty_customer_id
FROM staging_sales;

--Duplicate checks
SELECT
    order_id,
    product_id,
    COUNT(*)
FROM staging_sales
GROUP BY 1,2
HAVING COUNT(*) > 1;

--8 order-product combinations appear more than once. Potential violations of the future primary key (order_id, product_id)
--Checking uniqueness of potential keys and ids: product_id, customer_id and order_id

SELECT
customer_id,
count(DISTINCT customer_name)
from staging_sales
group by 1
having count(DISTINCT customer_name) > 1;

--No customer_id is associated with more than one customer_name

SELECT
product_id,
COUNT(DISTINCT product_name)
from staging_sales
group by product_id
HAVING COUNT(DISTINCT product_name) > 1;

--32 product_ids are associated with more than one product_name, checking if this might be a misspelling error

SELECT product_id, product_name
FROM staging_sales
WHERE product_id = 'FUR-BO-10002213'

--Product names for this id FUR-BO-10002213 are completely different: DMI Eclipse Executive Suite Bookcases and Sauder Forest Hills Library, Woodland Oak Finish 
-- Some product_ids are associated with multiple product_names.
--Let's check if the same issue occurs for the combination of product_id + category or product_id + subcategory

SELECT
    product_id,
	COUNT(DISTINCT category) as category_count
FROM staging_sales
GROUP BY product_id
HAVING COUNT(DISTINCT category) > 1;

SELECT
    product_id,
	COUNT(DISTINCT sub_category) as sub_category_count
FROM staging_sales
GROUP BY product_id
HAVING COUNT(DISTINCT sub_category) > 1;

--Result is empty so the products are classified in a unified and consistent manner.
--Checking if the same issue appears the other way around - if the same product_names can be associated with multiple product_ids

SELECT
    product_name,
    COUNT(DISTINCT product_id)
FROM staging_sales
GROUP BY product_name
HAVING COUNT(DISTINCT product_id) > 1;

--Some product_names are associated with more than one product_id.
--This may indicated different product variants

SELECT DISTINCT
    product_id,
    product_name,
    category,
    sub_category
FROM staging_sales
WHERE product_name = 'Avery Non-Stick Binders';

--Although the example product Avery Non-Stick Binders is associated with more than one id, it has the same category and subcategory
--in each case.

-- Conclusion: the biggest issue here is that some product_ids are associated with multiple product_names.
-- This issue appears to originate from the source data and should be considered during further analysis.

--2. Dates
--Checking for anomalies in dates e. g. ship_date sooner then the order_date, max and min values, null checks

SELECT 
	order_date,
	ship_date
FROM staging_sales
WHERE order_date IS NULL
	OR ship_date IS NULL
--No NULLS detected
	
SELECT 
	order_id,
	order_date,
	ship_date
FROM staging_sales
WHERE order_date > ship_date

--No anomalies detected
SELECT
	MAX(order_date),
	MIN(order_date),
	MAX(ship_date),
	MIN(ship_date)
from staging_sales

--Date ranges seem reasonable

--3. Text columns
--NULL checks

SELECT *
FROM staging_sales
WHERE
       TRIM(customer_name) = ''
    OR TRIM(product_name) = ''
    OR TRIM(category) = ''
    OR TRIM(sub_category) = ''
    OR TRIM(segment) = ''
    OR TRIM(country) = ''
    OR TRIM(city) = ''
    OR TRIM(state) = ''
    OR TRIM(region) = ''
    OR TRIM(ship_mode) = '';

--Checking for anomalies in more categorical data

SELECT DISTINCT(segment)
FROM staging_sales;

SELECT DISTINCT(ship_mode)
FROM staging_sales;

--No inconistency detected

--4. Numeric values
--Sales column contains many NULL values - checking for their exact % appearance

SELECT
	COUNT(*) as total_rows,
	COUNT(*) - COUNT(sales) AS missing_sales,
	ROUND(100.0 * (COUNT(*) - COUNT(sales)) / COUNT(*), 2) as missing_sales_pct
FROM staging_sales;

--Anomalies checks for sales column

SELECT
    MIN(sales),
    MAX(sales),
    AVG(sales)
FROM staging_sales;

--Min sales values is more then 0; max and average also seem reasonable

/*5. Data quality assessment summary:
- customer_id uniquely identifies customers.
- Some product_ids are associated with multiple product_names.
- category and sub_category assignments remain consistent.
- missing sales values require special attention during subsequent analysis.

*/