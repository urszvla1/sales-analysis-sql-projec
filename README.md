**Sales Analysis SQL Project**

**Project Overview**
This project presents a complete sales analytics workflow built using PostgreSQL.

**Project Workflow**
The project follows a complete analytical pipeline:

Raw data (supermarket_sales.csv) was cleaned and standardised using Python (00_sales_data_cleanup.py).
The cleaned dataset (supermarket_sales_clean.csv) was imported into PostgreSQL through a staging table (staging_sales).
Data quality checks were performed before loading data into the target model.

A relational model consisting of:

customers
products
orders
order_items
was created.

ETL procedures loaded data from the staging table into the analytical model.

Post-ETL validation checks confirmed data completeness and referential integrity.

Business analysis was performed, including:

revenue analysis,
customer value analysis,
product category analysis,
sales trend analysis,
cohort analysis,
customer retention analysis.

**Technologies:**
PostgreSQL
SQL
Python (pandas)
ETL
Window Functions
Cohort Analysis

**Repository Structure**
00_sales_data_cleanup.py
01_staging_table.sql
02_before_ETL_checks.sql
03_tables_creation.sql
04_etl.sql
05_post_etl_checks.sql
06_orders_product_analysis.sql
07_cohort_analysis.sql
