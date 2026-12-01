DROP TABLE IF EXISTS public.staging_sales;

CREATE TABLE IF NOT EXISTS public.staging_sales
(
	order_id TEXT,
	order_date DATE,
	ship_date DATE,
	ship_mode TEXT,
	customer_id TEXT,
	customer_name TEXT,
	segment TEXT,
	country TEXT,
	city TEXT,
	state TEXT,
	postal_code TEXT,
	region TEXT,
	product_id TEXT,
	category TEXT,
	sub_category TEXT,
	product_name TEXT,
	sales NUMERIC(10,2)
)

TABLESPACE pg_default;
ALTER TABLE IF EXISTS public.staging_sales
    OWNER to postgres;
