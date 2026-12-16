-- ETM 538, Week 7 video: Lab: building metric views over the gold layer
--
-- Run these in your workspace after your gold models are built. Every query filters to
-- 2017, so the drops don't change the results.
-- Replace dbt_yourname_gold with your gold schema everywhere (Edit > Find and replace).
-- Column names follow the reference models: if yours differ, change them to match.
-- Run one statement at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter
-- (Windows).

-- ---------------------------------------------------------------------
-- Create the metric view (the course definitions: canceled and unavailable orders never count)
-- ---------------------------------------------------------------------
-- Keep this statement as a .sql file in your team repo (metric_views/shared/mv_sales.sql)
-- and rerun it after any change to the YAML.
CREATE OR REPLACE VIEW workspace.dbt_yourname_gold.mv_sales
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: >
  Olist marketplace sales at the order item grain. Canceled and unavailable
  orders never count. Amounts are in Brazilian reais (BRL).
source: workspace.dbt_yourname_gold.fct_order_items
filter: source.order_status NOT IN ('canceled', 'unavailable')
joins:
  - name: customer
    source: workspace.dbt_yourname_gold.dim_customer
    'on': source.customer_key = customer.customer_key
  - name: purchase_date
    source: workspace.dbt_yourname_gold.dim_date
    'on': source.purchase_date_key = purchase_date.date_key
fields:
  - name: purchase_month
    expr: DATE_TRUNC('MONTH', source.order_purchase_timestamp)
    display_name: Purchase Month
    comment: Month the order was placed
    synonyms: ['month', 'order month']
  - name: purchase_year
    expr: purchase_date.calendar_year
    display_name: Purchase Year
    synonyms: ['year']
  - name: purchase_day_type
    expr: CASE WHEN purchase_date.is_weekend THEN 'Weekend' ELSE 'Weekday' END
    display_name: Weekday or Weekend
    comment: Whether the order was placed on a Saturday or Sunday
    synonyms: ['weekend', 'day type']
  - name: product_category
    expr: source.product_category
    display_name: Product Category
    comment: Product category name in English
    synonyms: ['category', 'department']
  - name: customer_state
    expr: customer.observed_state
    display_name: Customer State
    comment: State where the customer lived when the order was placed
    synonyms: ['state', 'UF']
measures:
  - name: revenue
    expr: SUM(source.price)
    display_name: Revenue (BRL)
    comment: Item price, excluding freight
    synonyms: ['sales', 'item revenue', 'merchandise revenue']
  - name: orders
    expr: COUNT(DISTINCT source.order_id)
    display_name: Orders
    synonyms: ['order count', 'number of orders']
  - name: customers
    expr: COUNT(DISTINCT source.customer_unique_id)
    display_name: Customers
    comment: People, counted with customer_unique_id (customer_id changes with every order)
    synonyms: ['buyers', 'unique customers']
  - name: average_order_value
    expr: SUM(source.price + source.freight_value) / COUNT(DISTINCT source.order_id)
    display_name: Average Order Value (BRL)
    comment: Item price plus freight per order
    synonyms: ['AOV', 'average basket', 'average ticket']
$$;
-- Result: the view appears in your gold schema with a metric view icon.


-- ---------------------------------------------------------------------
-- Query it: every measure goes inside MEASURE()
-- ---------------------------------------------------------------------
SELECT customer_state,
       MEASURE(orders)                        AS orders,
       ROUND(MEASURE(revenue), 2)             AS revenue,
       ROUND(MEASURE(average_order_value), 2) AS aov
FROM workspace.dbt_yourname_gold.mv_sales
WHERE purchase_year = 2017
GROUP BY customer_state
ORDER BY revenue DESC
LIMIT 5;
-- Result: SP 17,423 orders, 2,190,452.45, 142.88; RJ 6,138, 901,158.52, 169.68;
-- MG 5,323, 717,852.50, 157.19; RS 2,631, 356,704.72, 158.95; PR 2,229, 294,101.24, 154.32.

SELECT purchase_day_type,
       MEASURE(orders)                        AS orders,
       ROUND(MEASURE(average_order_value), 2) AS aov
FROM workspace.dbt_yourname_gold.mv_sales
WHERE purchase_year = 2017
GROUP BY purchase_day_type;
-- Result: Weekday 33,989 orders, 160.41; Weekend 10,386 orders, 157.74.

SELECT MEASURE(orders)                        AS orders,
       ROUND(MEASURE(revenue), 2)             AS revenue,
       ROUND(MEASURE(average_order_value), 2) AS aov
FROM workspace.dbt_yourname_gold.mv_sales
WHERE purchase_month = '2017-10-01';
-- Result: 4,547 orders; 660,179.62; AOV 168.19 (answer 3 in the V7.1 queries).


-- ---------------------------------------------------------------------
-- Reconcile one number by hand: the SP row, written the long way
-- ---------------------------------------------------------------------
SELECT COUNT(DISTINCT f.order_id) AS orders,
       ROUND(SUM(f.price), 2)     AS revenue,
       ROUND(SUM(f.price + f.freight_value) / COUNT(DISTINCT f.order_id), 2) AS aov
FROM workspace.dbt_yourname_gold.fct_order_items f
JOIN workspace.dbt_yourname_gold.dim_customer c ON f.customer_key = c.customer_key
WHERE c.observed_state = 'SP'
  AND f.order_status NOT IN ('canceled', 'unavailable')
  AND f.purchase_date_key BETWEEN 20170101 AND 20171231;
-- Result: 17,423 orders; 2,190,452.45; AOV 142.88. The same as the SP row above.


-- ---------------------------------------------------------------------
-- The ratio trap: an average of item rows is not average order value
-- ---------------------------------------------------------------------
SELECT ROUND(AVG(price + freight_value), 2) AS average_item_row
FROM workspace.dbt_yourname_gold.fct_order_items
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND purchase_date_key BETWEEN 20170101 AND 20171231;
-- Result: 140.08. The metric view's average order value for 2017 is 159.79 (44,375 orders).
