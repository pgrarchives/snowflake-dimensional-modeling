-- Run after loading the five staging tables from S3 as described in README.
-- Select your own Snowflake warehouse/database/schema before running.
-- These scripts create or replace analytical objects, so use a development schema.
CREATE OR REPLACE TABLE dim_users AS SELECT DISTINCT user_id FROM orders WHERE user_id IS NOT NULL;
CREATE OR REPLACE TABLE dim_products AS SELECT DISTINCT product_id, product_name FROM products;
CREATE OR REPLACE TABLE dim_aisles AS SELECT DISTINCT aisle_id, aisle FROM aisles;
CREATE OR REPLACE TABLE dim_departments AS SELECT DISTINCT department_id, department FROM departments;
CREATE OR REPLACE TABLE dim_orders AS SELECT DISTINCT order_id, order_number, order_dow, order_hour_of_day, days_since_prior_order FROM orders;

CREATE OR REPLACE TABLE fact_order_products AS
SELECT op.order_id, op.product_id, o.user_id, p.department_id, p.aisle_id,
       op.add_to_cart_order, op.reordered
FROM order_products op
JOIN orders o ON op.order_id = o.order_id
JOIN products p ON p.product_id = op.product_id;

-- Each query should return zero rows for key uniqueness and referential checks.
SELECT user_id, COUNT(*) AS n FROM dim_users GROUP BY user_id HAVING COUNT(*) > 1;
SELECT product_id, COUNT(*) AS n FROM dim_products GROUP BY product_id HAVING COUNT(*) > 1;
SELECT order_id, product_id, COUNT(*) AS n FROM fact_order_products GROUP BY 1, 2 HAVING COUNT(*) > 1;
SELECT f.order_id, f.product_id FROM fact_order_products f
LEFT JOIN dim_users u ON u.user_id = f.user_id
LEFT JOIN dim_products p ON p.product_id = f.product_id
LEFT JOIN dim_orders o ON o.order_id = f.order_id
LEFT JOIN dim_aisles a ON a.aisle_id = f.aisle_id
LEFT JOIN dim_departments d ON d.department_id = f.department_id
WHERE u.user_id IS NULL OR p.product_id IS NULL OR o.order_id IS NULL OR a.aisle_id IS NULL OR d.department_id IS NULL;

-- Example analytics
SELECT d.department, COUNT(*) AS products_ordered
FROM fact_order_products f JOIN dim_departments d ON f.department_id = d.department_id
GROUP BY 1 ORDER BY 2 DESC;
