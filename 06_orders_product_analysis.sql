/*
====================================
BUSINESS ANALYSIS
====================================

The aim of this business analysis is to understand the revenue structure and identify the most valuable customers and products. 
We aim to answer the following questions:
How is order value distributed?
How concentrated is revenue?
How does the order volume change over time?
Which products generate the most revenue?
Which customers are the most valuable?

*/
‌

/*
1. Revenue Analysis
We begin by preparing the data for analysis and creating reusable analytical views. 
We check if one order consists of many entities.
*/

SELECT order_id, COUNT(*)
FROM orders_items
GROUP BY order_id
HAVING COUNT(*) > 1

CREATE OR REPLACE VIEW orders_base AS
SELECT
    order_id,
    SUM(COALESCE(sales, 0)) AS sales_sum
FROM orders_items
GROUP BY order_id;

--We also create view for basic statistics that we can use later.
DROP VIEW IF EXISTS stats;

CREATE VIEW stats AS
SELECT
PERCENTILE_CONT(0.25) WITHIN GROUP(ORDER BY sales_sum) as q1,
PERCENTILE_CONT(0.75) WITHIN GROUP(ORDER BY sales_sum) as q3,
PERCENTILE_CONT(0.90) WITHIN GROUP(ORDER BY sales_sum) as p90,
PERCENTILE_CONT(0.95) WITHIN GROUP(ORDER BY sales_sum) as p95,
PERCENTILE_CONT(0.99) WITHIN GROUP(ORDER BY sales_sum) as p99
FROM orders_base;

/*
2. Order Value Distribution
We analyse order value distribution based on descriptive statistics such as the average, median and standard deviation.
*/

SELECT
MIN(sales_sum) as min_order_value,
MAX(sales_sum) as max_order_value,
ROUND(AVG(sales_sum)::numeric, 2) as avg_order_value,
ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER by sales_sum)::numeric, 2) as median,
ROUND(STDDEV(sales_sum)::numeric, 2) as std
FROM orders_base;

--Average order value is higher than the median which indicates right-skewed data distribution.
--Most of the orders have a relatively low value and the average is inflated by a small number of high-value orders.
SELECT
    COUNT(*) FILTER (
        WHERE sales_sum < (st.q1 - 1.5 * (st.q3 - st.q1))
    ) AS lower_outliers,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE sales_sum < (st.q1 - 1.5 * (st.q3 - st.q1))
    ) / COUNT(*), 2) AS lower_outliers_pct,
    COUNT(*) FILTER (
        WHERE sales_sum > (st.q3 + 1.5 * (st.q3 - st.q1))
    ) AS upper_outliers,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE sales_sum > (st.q3 + 1.5 * (st.q3 - st.q1))
    ) / COUNT(*), 2) AS upper_outliers_pct
FROM orders_base os
CROSS JOIN stats st;

--We confirm this observation by an outlier analysis using the IQR method.
--There are 462 outliers, which constitute 9.4% of all orders.

--We analyse orders above 90., 95. and 99. percentiles to determine
--their contribution to total revenue.

SELECT
sub.segment
,sum(sub.sales_sum) as segment_revenue
,sum(sum(sub.sales_sum)) over() as total_revenue
,ROUND((100.0 * sum(sub.sales_sum) / sum(sum(sub.sales_sum)) over())::numeric, 2) as revenue_share
,count(sub.order_id) as num_orders
,ROUND((100.0 * count(sub.order_id) / sum(count(sub.order_id)) over())::numeric, 2) as orders_share
FROM
	(
	SELECT
	order_id
	,sales_sum
	,CASE 
		WHEN sales_sum >= p99 THEN 'p99'
		WHEN sales_sum >= p95 THEN 'p95'
		WHEN sales_sum >= p90 THEN 'p90'
		ELSE 'below_p90'
	END AS segment
	FROM orders_base o CROSS JOIN stats s
	) sub
group by sub.segment
ORDER BY segment_revenue DESC

/*
Conclusion

Orders above the 90 percentile represent approximately 10% of all orders but generate 54% of total revenue.
This indicates that the revenue is highly concentrated in a relatively small number of high-value transactions.
These transactions are key purchases for the company.
*/

--We also check the value distribution using the ntile function.
--We divide the orders into five equally sized groups.
--It helps us understand the difference between the highest and lowest orders.

SELECT value_segment,
min(sales_sum) as lower_bound,
max(sales_sum) as upper_bound,
count(sales_sum) as num_of_ord_values
FROM
	(SELECT *,
	ntile(5) OVER (ORDER BY sales_sum) as value_segment
	FROM orders_base) t
GROUP BY value_segment
ORDER BY value_segment

/*
Conclusion

The first four quintiles show relatively stable order value ranges.

The highest-value quintile exhibits much greater variability, confirming the
presence of exceptionally large orders.

Additionally, 80% of orders have a value below 653.41, indicating that a
typical order is relatively small and that a significant share of revenue is
driven by a limited number of high-value transactions.
*/


--Order Analysis over time

WITH monthly as (SELECT
DATE_TRUNC('month', order_date)::date as month_year
,EXTRACT(YEAR FROM order_date) as year
,count(order_id) as num_of_orders
FROM orders
GROUP BY 1, 2
ORDER BY month_year)
SELECT
month_year
,num_of_orders
,ROUND(avg(num_of_orders) over (partition by year), 2) as avg_per_year
FROM
monthly

/*
Conclusion

The average number of monthly orders increased steadily each year,
from 78.92 orders per month in 2015 to 138.25 orders per month in 2018.

This indicates a consistent increase in customer activity and overall business growth during the analysed period.
*/

/*
3. Customer Value Analysis
We analyse customer value based on revenue generated, number of orders placed and average order value.
*/

WITH orders_level AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.sales) AS order_value
    FROM orders o
    JOIN orders_items oi
        ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
)
SELECT
	RANK() OVER (
	ORDER BY SUM(ol.order_value) DESC
	) AS revenue_rank,
    ol.customer_id,
    c.customer_name,
    COUNT(DISTINCT ol.order_id) AS num_of_orders,
    SUM(ol.order_value) AS revenue_per_customer,
    ROUND(AVG(ol.order_value)::numeric, 2) AS average_order_value
FROM orders_level ol
JOIN customers c
    ON ol.customer_id = c.customer_id
GROUP BY ol.customer_id, c.customer_name
ORDER BY revenue_per_customer DESC
LIMIT 20

--What percent of the revenue is generated by a given customer? 
--Which customers are the most valuable?


WITH orders_level AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.sales) AS order_value
    FROM orders o
    JOIN orders_items oi
        ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
), 
customer_value AS (
	SELECT
	customer_id,
	sum(order_value) as sum_value
	from orders_level
	GROUP BY customer_id
),
customer_share AS (
	SELECT 
	customer_id,
	sum_value,
	ROUND(100.0 * sum_value/
	SUM(sum_value) OVER(), 2) as customer_perc_value
	FROM customer_value)
	
	SELECT
	RANK() OVER (
	ORDER BY sum_value DESC
	) AS revenue_rank,
	customer_id,
	sum_value,
	customer_perc_value,
	ROUND(SUM(customer_perc_value) OVER (ORDER BY sum_value DESC), 2) as customer_pct_cum
	FROM customer_share
	ORDER BY sum_value DESC

/*
Conclusion

Ranking customers by revenue allows us to identify the most valuable customers
based on total revenue generated, number of orders placed and average order value.

Revenue is concentrated among a relatively small group of customers, suggesting
that retaining high-value customers should be a key business priority.
*/

/*
4. Category and subcategory Analysis
*/

SELECT
p.category,
count(oi.order_id) as frequency
FROM orders_items oi LEFT JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY frequency DESC

/*
Conclusion

The Office Supplies category clearly dominates in terms of order volume.

More than half of all orders contain products from this category.

However, order frequency alone does not indicate business value, therefore
a revenue-based analysis is required to determine which category generates
the highest revenue.
*/

SELECT
p.category,
p.sub_category,
count(*) as frequency,
sum(oi.sales) as revenue_per_subcat,
sum(sum(oi.sales)) OVER (PARTITION BY p.category) as revenue_per_cat,
ROUND(100.0 * sum(oi.sales) / sum(sum(oi.sales)) OVER (PARTITION BY p.category), 2) as revenue_share_pct
FROM orders_items oi LEFT JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY revenue_per_cat DESC
/*
Conclusion

Technology generated the highest revenue despite having fewer orders than Office Supplies.

Within the Technology category, Phones represent the most important sub-category,
contributing approximately 40% of total category revenue.

Within Furniture, Chairs (45%) and Tables (28%) account for more than 70% of category revenue.

Within Office Supplies, Storage (31%) and Binders (29%) generate the largest share of revenue.

These findings demonstrate that sales frequency does not always translate into revenue generation.
*/




