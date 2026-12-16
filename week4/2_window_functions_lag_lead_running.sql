-- ETM 538, Week 4 video: Window functions II: LAG, LEAD, running totals and repeat customers
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- LAG and LEAD: the previous and next row
-- ---------------------------------------------------------------------
WITH daily AS (
  SELECT CAST(order_purchase_timestamp AS DATE) AS order_date,
         COUNT(*) AS orders
  FROM orders
  WHERE order_purchase_timestamp >= '2017-11-18'
    AND order_purchase_timestamp <  '2017-12-01'
  GROUP BY CAST(order_purchase_timestamp AS DATE)
)
SELECT order_date, orders,
       LAG(orders) OVER (ORDER BY order_date)          AS prev_day,
       orders - LAG(orders) OVER (ORDER BY order_date) AS change,
       LEAD(orders) OVER (ORDER BY order_date)         AS next_day
FROM daily
ORDER BY order_date;
-- Result: 13 rows. Nov 23: 283 orders; Nov 24 (Black Friday): 1,176, change +893, next_day 499;
-- Nov 25: 499, change -677. The first row has no prev_day and the last has no next_day.


-- ---------------------------------------------------------------------
-- Running totals and moving averages
-- ---------------------------------------------------------------------
WITH daily AS (
  SELECT CAST(order_purchase_timestamp AS DATE) AS order_date,
         COUNT(*) AS orders
  FROM orders
  WHERE order_purchase_timestamp >= '2017-11-01'
    AND order_purchase_timestamp <  '2017-12-01'
  GROUP BY CAST(order_purchase_timestamp AS DATE)
)
SELECT order_date, orders,
       SUM(orders) OVER (ORDER BY order_date) AS running_total,
       ROUND(AVG(orders) OVER (
         ORDER BY order_date
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ), 1) AS avg_7_days
FROM daily
ORDER BY order_date;
-- Result: 30 rows. Running total: Nov 23 4,105; Nov 24 5,281; Nov 30 7,544 (all of November).
-- 7-day average: Nov 7 140.9; Nov 23 206.6; Nov 24 346.4; Nov 30 491.3.
-- The first six rows average fewer than seven days.


-- ---------------------------------------------------------------------
-- WHERE runs before the window
-- ---------------------------------------------------------------------
-- Wrong: the running total starts counting in 2017.
WITH first_sale AS (
  SELECT i.seller_id, MIN(o.order_purchase_timestamp) AS first_order_ts
  FROM order_items i
  JOIN orders o ON i.order_id = o.order_id
  GROUP BY i.seller_id
),
monthly AS (
  SELECT DATE_TRUNC('MONTH', first_order_ts) AS first_month,
         COUNT(*) AS new_sellers
  FROM first_sale
  GROUP BY DATE_TRUNC('MONTH', first_order_ts)
)
SELECT first_month, new_sellers,
       SUM(new_sellers) OVER (ORDER BY first_month) AS sellers_so_far
FROM monthly
WHERE first_month >= '2017-01-01'
ORDER BY first_month;
-- Result: wrong. sellers_so_far starts at 151 in January 2017 and ends at 1,927,
-- because WHERE removed the 145 sellers who started in 2016 before the window ran.

-- Right: compute the window first, filter afterward.
WITH first_sale AS (
  SELECT i.seller_id, MIN(o.order_purchase_timestamp) AS first_order_ts
  FROM order_items i
  JOIN orders o ON i.order_id = o.order_id
  GROUP BY i.seller_id
),
monthly AS (
  SELECT DATE_TRUNC('MONTH', first_order_ts) AS first_month,
         COUNT(*) AS new_sellers
  FROM first_sale
  GROUP BY DATE_TRUNC('MONTH', first_order_ts)
),
running AS (
  SELECT first_month, new_sellers,
         SUM(new_sellers) OVER (ORDER BY first_month) AS sellers_so_far
  FROM monthly
)
SELECT *
FROM running
WHERE first_month >= '2017-01-01'
ORDER BY first_month;
-- Result: right. January 2017: 151 new, 296 so far; February 2018: 2,072 so far.


-- ---------------------------------------------------------------------
-- Repeat customers: the building blocks
-- ---------------------------------------------------------------------
-- One person's order history. DATEDIFF takes the later date first.
SELECT c.customer_unique_id,
       o.order_purchase_timestamp,
       o.order_status,
       ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                          ORDER BY o.order_purchase_timestamp) AS order_number,
       LAG(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id
                                             ORDER BY o.order_purchase_timestamp) AS previous_order,
       DATEDIFF(o.order_purchase_timestamp,
                LAG(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id
                                                      ORDER BY o.order_purchase_timestamp)) AS days_since_previous
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_unique_id = '8d50f5eadf50201ccdcedfb9e2ac8455'
ORDER BY o.order_purchase_timestamp;
-- Result: 10 orders from May 15 to November 22, 2017. Order 2 came 34 days after order 1;
-- order 4 came 1 day after order 3 (status unavailable).
