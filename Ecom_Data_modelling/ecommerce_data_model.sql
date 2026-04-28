CREATE DATABASE IF NOT EXISTS ecom_db;

USE DATABASE ecom_db;

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics

USE SCHEMA raw;
CREATE TABLE raw_customers (
customer_id INT,
name STRING,
region STRING,
signup_date DATE
);

INSERT INTO raw_customers VALUES
(1, 'John Doe', 'US', '2023-01-01'),
(2, 'Jane Smith', 'UK', '2023-02-10'),
(3, 'Amruth', 'IN', '2023-03-15');

select * from raw_customers;


-- #Products
CREATE TABLE raw_products (
    product_id INT,
    category STRING,
    price FLOAT
);

INSERT INTO raw_products VALUES
(101, 'Electronics', 500),
(102, 'Clothing', 50),
(103, 'Books', 20);

select * from raw_products;


-- #campaigns
CREATE TABLE raw_campaigns (
    campaign_id INT,
    channel STRING,
    source STRING
);

INSERT INTO raw_campaigns VALUES
(201, 'Google Ads', 'Search'),
(202, 'Facebook', 'Social'),
(203, 'Email', 'Newsletter');

select * from raw_campaigns;

-- #Orders

CREATE TABLE raw_orders (
    order_id INT,
    customer_id INT,
    order_ts TIMESTAMP,
    campaign_id INT
);

INSERT INTO raw_orders VALUES
(1001, 1, '2024-01-01 10:00:00', 201),
(1002, 2, '2024-01-02 11:00:00', 202),
(1003, 1, '2024-01-03 12:00:00', 203);

select * from raw_orders;

#raw_order_items

CREATE TABLE raw_order_items (
    order_id INT,
    product_id INT,
    quantity INT,
    price FLOAT
);

INSERT INTO raw_order_items VALUES
(1001, 101, 1, 500),
(1002, 102, 2, 50),
(1003, 103, 3, 20);
SELECT * FROM raw_order_items;


SELECT * FROM raw_products;
SELECT * FROM raw_campaigns;
SELECT * FROM raw_orders;
SELECT * FROM raw_order_items;

-- ##Buiild first dmoiension Table(dim_customers)

USE SCHEMA analytics;

CREATE TABLE dim_customers AS 
SELECT DISTINCT
customer_id,
name,
region,
signup_date
FROM raw.raw_customers;

select * from dim_customers;

-- #dim_products
CREATE TABLE dim_products AS
SELECT DISTINCT
    product_id,
    category,
    price AS base_price
FROM raw.raw_products;
select * from dim_products;

-- #dim_campaigns
CREATE TABLE dim_campaigns AS
SELECT DISTINCT
    campaign_id,
    channel,
    source
FROM raw.raw_campaigns;
select * from dim_campaigns;

-- #dim_date
CREATE TABLE dim_date AS
SELECT DISTINCT
    TO_NUMBER(TO_CHAR(order_ts, 'YYYYMMDD')) AS date_key,
    DATE(order_ts) AS date,
    DAY(order_ts) AS day,
    WEEK(order_ts) AS week,
    MONTH(order_ts) AS month,
    QUARTER(order_ts) AS quarter,
    YEAR(order_ts) AS year
FROM raw.raw_orders;
select * from dim_date;

SELECT * FROM dim_products;
SELECT * FROM dim_campaigns;
SELECT * FROM dim_date;

-- #Building Fact Tables
CREATE TABLE fact_order_items AS
SELECT
    oi.order_id,
    o.customer_id,
    oi.product_id,
    o.campaign_id,
    o.order_ts,
    oi.quantity,
    oi.price,
    oi.quantity * oi.price AS revenue
FROM raw.raw_order_items oi
JOIN raw.raw_orders o
    ON oi.order_id = o.order_id;

select * from fact_order_items;

-- #adding Primary keys (Dimensions)
ALTER TABLE dim_customers
ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);

ALTER TABLE dim_products
ADD CONSTRAINT pk_products PRIMARY KEY (product_id);

ALTER TABLE dim_campaigns
ADD CONSTRAINT pk_campaigns PRIMARY KEY (campaign_id);

ALTER TABLE dim_date
ADD CONSTRAINT pk_date PRIMARY KEY (date_key);

-- #addding foreign keys(fact_tables)
ALTER TABLE fact_order_items
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES dim_customers(customer_id);

ALTER TABLE fact_order_items
ADD CONSTRAINT fk_product
FOREIGN KEY (product_id)
REFERENCES dim_products(product_id);

ALTER TABLE fact_order_items
ADD CONSTRAINT fk_campaign
FOREIGN KEY (campaign_id)
REFERENCES dim_campaigns(campaign_id);

-- #Date key note

ALTER TABLE fact_order_items
ADD COLUMN date_key NUMBER;

UPDATE fact_order_items
SET date_key = TO_NUMBER(TO_CHAR(order_ts, 'YYYYMMDD'));

ALTER TABLE fact_order_items
ADD CONSTRAINT fk_date
FOREIGN KEY (date_key)
REFERENCES dim_date(date_key);



-- #writing business queries
-- 1. Revenue by Campaign
SELECT
    c.channel,
    c.source,
    SUM(f.revenue) AS total_revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_campaigns c
    ON f.campaign_id = c.campaign_id
GROUP BY c.channel, c.source
ORDER BY total_revenue DESC;

--2. Daily Revenue Trend
SELECT
    d.date,
    SUM(f.revenue) AS daily_revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_date d
    ON f.date_key = d.date_key
GROUP BY d.date
ORDER BY d.date;

--3. Top Products by Revenue
SELECT
    p.category,
    SUM(f.revenue) AS revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_products p
    ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;

-- 4. Customer Lifetime Value (CLV)
SELECT
    f.customer_id,
    SUM(f.revenue) AS total_spent
FROM analytics.fact_order_items f
GROUP BY f.customer_id
ORDER BY total_spent DESC;

-- 5. repeat Customers
SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS order_count
FROM analytics.fact_order_items
GROUP BY customer_id
HAVING COUNT(DISTINCT order_id) > 1;

-- 6. Revenue by region
SELECT
    c.region,
    SUM(f.revenue) AS total_revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_customers c
    ON f.customer_id = c.customer_id
GROUP BY c.region
ORDER BY total_revenue DESC;

-- 7. Conversion Proxy(Orders per campaign)
SELECT
    c.channel,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM analytics.fact_order_items f
JOIN analytics.dim_campaigns c
    ON f.campaign_id = c.campaign_id
GROUP BY c.channel
ORDER BY total_orders DESC;

-- 8. Cohurt Analysis 
SELECT
    c.signup_date,
    COUNT(DISTINCT f.customer_id) AS users,
    SUM(f.revenue) AS revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_customers c
    ON f.customer_id = c.customer_id
GROUP BY c.signup_date
ORDER BY c.signup_date;