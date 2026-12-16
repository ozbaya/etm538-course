-- ETM 538, Week 7 video: Lab: the Olist Modeled Genie space
--
-- Run these in your workspace after V7.3. Example SQL must not answer a golden question or
-- your own track questions.
-- Replace dbt_yourname_gold with your gold schema everywhere (Edit > Find and replace).
-- Column names follow the reference models: if yours differ, change them to match.
-- Run one statement at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter
-- (Windows).

-- ---------------------------------------------------------------------
-- Example SQL 1, using the metric view
-- ---------------------------------------------------------------------
-- Question: "Is the average basket bigger on weekends or on weekdays? Use 2017."
SELECT purchase_day_type,
       MEASURE(orders)                        AS orders,
       ROUND(MEASURE(average_order_value), 2) AS average_order_value
FROM workspace.dbt_yourname_gold.mv_sales
WHERE purchase_year = 2017
GROUP BY purchase_day_type;
-- Result: Weekday 33,989 orders, 160.41; Weekend 10,386 orders, 157.74.


-- ---------------------------------------------------------------------
-- Example SQL 2, the date dimension's second role
-- ---------------------------------------------------------------------
-- Question: "What share of each month's deliveries in 2017 arrived on a Saturday or Sunday?"
SELECT d.year_month                             AS delivery_month,
       COUNT(DISTINCT f.order_id)               AS deliveries,
       COUNT(DISTINCT CASE WHEN d.is_weekend THEN f.order_id END) AS weekend_deliveries,
       ROUND(100 * COUNT(DISTINCT CASE WHEN d.is_weekend THEN f.order_id END)
                 / COUNT(DISTINCT f.order_id), 1) AS weekend_pct
FROM workspace.dbt_yourname_gold.fct_order_items f
JOIN workspace.dbt_yourname_gold.dim_date d ON f.delivered_date_key = d.date_key
WHERE d.calendar_year = 2017
GROUP BY d.year_month
ORDER BY d.year_month;
-- Result: 12 rows. 2017-01: 283 deliveries, 10 on weekends, 3.5%. 2017-12: 7,205, 823, 11.4% (the highest).


-- ---------------------------------------------------------------------
-- Text instructions used in the video (Configure > Instructions > Text)
-- ---------------------------------------------------------------------
-- 1. For revenue, orders, customers and average order value, query the metric view mv_sales
--    with MEASURE(). Don't rebuild these metrics from fct_order_items.
-- 2. Dates in questions mean the purchase date unless the question says delivered.


-- ---------------------------------------------------------------------
-- Try it: ask Genie "What was the average basket in RJ in 2017?"
-- ---------------------------------------------------------------------
-- The answer to compare Genie's with:
SELECT ROUND(MEASURE(average_order_value), 2) AS aov
FROM workspace.dbt_yourname_gold.mv_sales
WHERE customer_state = 'RJ' AND purchase_year = 2017;
-- Result: 169.68.
