-- ETL Process:

CREATE TABLE customers (
	customer_id TEXT PRIMARY KEY,
	customer_name TEXT,
	segment TEXT
);

CREATE TABLE products (
	product_id TEXT PRIMARY KEY,
	product_name TEXT,
	category TEXT,
	sub_category TEXT
);

CREATE TABLE orders (
	order_id TEXT PRIMARY KEY,
	order_date DATE,
	ship_date DATE,
	ship_mode TEXT,
	customer_id TEXT REFERENCES customers(customer_id)
);

--Fact table
/*
Initially, the combination of order_id and product_id was considered as the primary key.
Further investigation revealed several cases where the combination of order_id and product_id appeared in the dataset with different sales values. 
Therefor this combination cannot uniquely identify records.
As the original dataset does not contain any unique line-item identifier, a surrogate key (order_item_id) was introduced to
uniquely identify each record.
*/
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id TEXT REFERENCES orders(order_id),
    product_id TEXT REFERENCES products(product_id),
    sales NUMERIC(10,2)
);


TRUNCATE TABLE orders_items;