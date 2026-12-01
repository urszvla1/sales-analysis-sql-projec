<h1 align="center">Sales Analysis – SQL Project</h1>

<h2>Project Overview</h2>

<p>
This project presents a complete sales analytics workflow built using <strong>PostgreSQL</strong>.
</p>

<h2>Project Workflow</h2>

<p>The project follows a complete analytical pipeline:</p>

<ol>
  <li>
    <strong>Data Cleaning and Preparation</strong>
    <ul>
      <li>Raw data (<code>supermarket_sales.csv</code>) was cleaned and standardised using Python (pandas).</li>
      <li>The cleaning process was implemented in <code>00_sales_data_cleanup.py</code>.</li>
    </ul>
  </li>
  <li>
    <strong>Data Import and Staging</strong>
    <ul>
      <li>The cleaned dataset (<code>supermarket_sales_clean.csv</code>) was imported into PostgreSQL through a staging table (<code>staging_sales</code>).</li>
      <li>Data quality checks were performed before loading data into the target model.</li>
    </ul>
  </li>
  <li>
    <strong>Database Design</strong>
    <p>A relational database model consisting of four tables was created:</p>
    <ul>
      <li><code>customers</code></li>
      <li><code>products</code></li>
      <li><code>orders</code></li>
      <li><code>order_items</code></li>
    </ul>
  </li>
  <li>
    <strong>ETL Process</strong>
    <ul>
      <li>ETL procedures loaded data from the staging table into the analytical model.</li>
    </ul>
  </li>
  <li>
    <strong>Post-ETL Validation</strong>
    <ul>
      <li>Validation checks confirmed data completeness and referential integrity.</li>
    </ul>
  </li>
  <li>
    <strong>Business Analysis</strong>
    <p>Business analysis was performed in the following areas:</p>
    <ul>
      <li>Revenue analysis</li>
      <li>Customer value analysis</li>
      <li>Product category analysis</li>
      <li>Sales trend analysis</li>
      <li>Cohort analysis</li>
      <li>Customer retention analysis</li>
    </ul>
  </li>
</ol>

<h2>Technologies &amp; Tools</h2>

<table>
  <thead>
    <tr>
      <th align="left">Technology</th>
    </tr>
  </thead>
  <tbody>
    <tr><td>PostgreSQL</td></tr>
    <tr><td>SQL</td></tr>
    <tr><td>Python (pandas)</td></tr>
    <tr><td>ETL</td></tr>
    <tr><td>Window Functions</td></tr>
    <tr><td>Cohort Analysis</td></tr>
  </tbody>
</table>

<h2>Repository Structure</h2>

<pre>
sales-analysis-sql/
│
├── 00_sales_data_cleanup.py
├── 01_staging_table.sql
├── 02_before_ETL_checks.sql
├── 03_tables_creation.sql
├── 04_etl.sql
├── 05_post_etl_checks.sql
├── 06_orders_product_analysis.sql
└── 07_cohort_analysis.sql
</pre>
