/*
ETL Process

This script loads data from the staging table into the analytical data model.

The loading process populates:
- customers
- products
- orders
- order_items

Data quality checks performed in previous steps influenced several loading decisions,
including the handling of product identifiers and fact table records.
*/



--As proven in the previous step, customer_id uniquely identifies each customer
INSERT INTO customers
SELECT DISTINCT customer_id, customer_name, segment
FROM staging_sales
ON CONFLICT (customer_id) DO NOTHING;


/*
Some product_ids are associated with multiple product_names.
Since the issue affects only 32 out of 1892 products (1.7%),
product_id is treated as the authoritative identifier.
During loading, the first encountered product_name is retained.
*/
INSERT INTO products
SELECT DISTINCT product_id, product_name, category, sub_category
FROM staging_sales
ON CONFLICT (product_id) DO NOTHING;

INSERT INTO orders
SELECT DISTINCT order_id, order_date, ship_date, ship_mode, customer_id
FROM staging_sales
ON CONFLICT (order_id) DO NOTHING;

/*
Inserting records into the orders_items fact table.
Data quality checks from previous steps revealed that some order-product combinations occur multiple times with different sales values.
Therefore, all observations are preserved and no deduplication is performed during loading.
*/
INSERT INTO orders_items (
    order_id,
    product_id,
    sales
)
SELECT
    order_id,
    product_id,
    sales
FROM staging_sales;









