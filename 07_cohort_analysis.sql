
/*
====================================
COHORT ANALYSIS
====================================

This analysis focuses on customer acquisition and customer retention.

Customers are assigned to monthly cohorts based on the date of their first purchase.
*/

-- Customer Acquisition Trend

WITH first_orders AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_sale,
		TO_CHAR(MIN(order_date), 'YYYY Month') as year_month_fs
    FROM orders
    GROUP BY customer_id
)
SELECT 
year_num,
month_num,
year_month_fs,
first_order_count as new_customers,
ROUND(first_order_count * 1.00 / 
sum(first_order_count) over (partition by year_num), 2) * 100 as new_customers_prct_per_year,
ROW_NUMBER() OVER (PARTITION BY year_num ORDER BY first_order_count DESC) as new_customers_rank_high,
ROW_NUMBER() OVER (PARTITION BY year_num ORDER BY first_order_count) as new_customers_rank_low
from
(SELECT
	date_part('year', first_sale) as year_num,
	date_part('month', first_sale) as month_num,
	year_month_fs,
	COUNT(*) as first_order_count
FROM first_orders
GROUP BY 1, 2, 3) a
ORDER BY year_num, month_num;

/*
Conclusion:

We analysed the dates of first purchases among our clients and the number/percentage of new clients in each month. 
Using monthly rankings, we can quickly identify which months recorded the highest and lowest customer acquisition rates within each year.
The customer acquisition rate varies across months, the pattern is not consistent from year to year.
*/


--Clients Retantion Rate (number and %)
WITH customer_cohort AS (
	SELECT
		customer_id,
		DATE_TRUNC('month', MIN(order_date))::date as cohort_month
	FROM
		orders
	GROUP BY customer_id
),
customer_activity AS (
	SELECT DISTINCT
		customer_id,
		DATE_TRUNC('month', order_date)::date as activity_month
	FROM
		orders
),
cohort_data as (
	SELECT
		cohort_month,
		activity_month,
		date_part('year', age(activity_month, cohort_month)) * 12 + date_part('month', age(activity_month, cohort_month))
		as cohort_period,
		count(distinct ca.customer_id) as customers_count
	FROM customer_cohort cc
	JOIN customer_activity ca
		ON cc.customer_id = ca.customer_id
	GROUP BY 1,2,3
				)
	SELECT
		cohort_month,
		activity_month,
		cohort_period,
		customers_count,
		ROUND(customers_count * 100.0 /
		first_value(customers_count) over (partition by cohort_month order by activity_month), 2) as retention_rate
	FROM cohort_data
	ORDER BY 1,3

/*
Conclusion
Customer retention is relatively low in the months immediately following acquisittion,
at least for cohorts containing relatively high number of customers (>10).

However, customers seem to reappear throughout the observed period,
indicating the many customers purchase infrequently rather
than becoming inactive after their first purchase.

This suggests a business model with recurring customer activity over longer period of time and relatively long purchase cycles. 
*/
