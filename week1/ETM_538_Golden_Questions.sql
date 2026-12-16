-- ETM 538 golden questions: the 20 instructor benchmark questions and their SQL answers
--
-- How to use this file
--   * In your "Olist Raw" Genie space, open Benchmarks > Add benchmark. For each question,
--     paste the question text (the line after the ID) and the SQL under it. Don't edit
--     either one.
--   * Add them in order, IQ01 to IQ20. The IDs and types match the rows on the Results tab
--     of the benchmark scorecard.
--   * Every question uses a fixed date range before March 1, 2018, so the data drops in
--     Weeks 6 and 7 never change the answers.
--   * Answers that return more than one row end with ORDER BY, because benchmarks compare
--     results row by row.
--   * Metric ambiguity questions (IQ11 to IQ15) are worded the way a manager would ask
--     them. The "Course definition" line says how this course defines the metric. You may
--     put definitions like these in a Genie space's instructions in Week 4. You may not use
--     these SQL answers, or close variants of them, as example SQL or instructions in any
--     Genie space.
--
-- Question types: IQ01 to IQ05 simple lookups, IQ06 to IQ10 joins and aggregation,
-- IQ11 to IQ15 metric ambiguity, IQ16 to IQ20 time and window logic.


-- =====================================================================================
-- Simple lookups
-- =====================================================================================

-- IQ01 (simple lookup)
-- How many orders placed in 2017 have the status "delivered"?
SELECT COUNT(*) AS delivered_orders
FROM workspace.olist_bronze.orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01';

-- IQ02 (simple lookup)
-- How many orders placed in January 2018 have the status "canceled"?
SELECT COUNT(*) AS canceled_orders
FROM workspace.olist_bronze.orders
WHERE order_status = 'canceled'
  AND order_purchase_timestamp >= '2018-01-01' AND order_purchase_timestamp < '2018-02-01';

-- IQ03 (simple lookup)
-- How many products in the product catalog have no product category?
SELECT COUNT(*) AS products_without_category
FROM workspace.olist_bronze.products
WHERE product_category_name IS NULL;

-- IQ04 (simple lookup)
-- How many orders placed in 2017 have no customer delivery date?
SELECT COUNT(*) AS orders_without_delivery_date
FROM workspace.olist_bronze.orders
WHERE order_delivered_customer_date IS NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01';

-- IQ05 (simple lookup)
-- On which day in 2017 were the most orders placed, counting orders of every status, and
-- how many orders were placed that day?
SELECT CAST(order_purchase_timestamp AS DATE) AS order_date,
       COUNT(*) AS orders
FROM workspace.olist_bronze.orders
WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01'
GROUP BY CAST(order_purchase_timestamp AS DATE)
ORDER BY orders DESC
LIMIT 1;


-- =====================================================================================
-- Joins and aggregation
-- =====================================================================================

-- IQ06 (joins and aggregation)
-- What were the top 5 product categories by item revenue (excluding freight) for orders
-- placed in 2017, excluding canceled and unavailable orders? Show category names in English.
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       ROUND(SUM(i.price), 2) AS revenue
FROM workspace.olist_bronze.order_items i
JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
JOIN workspace.olist_bronze.products p ON i.product_id = p.product_id
LEFT JOIN workspace.olist_bronze.product_category_name_translation t
  ON p.product_category_name = t.product_category_name
WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
  AND o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1
ORDER BY revenue DESC
LIMIT 5;

-- IQ07 (joins and aggregation)
-- How many different sellers sold at least one item in orders placed in December 2017,
-- excluding canceled and unavailable orders?
SELECT COUNT(DISTINCT i.seller_id) AS sellers
FROM workspace.olist_bronze.order_items i
JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
WHERE o.order_purchase_timestamp >= '2017-12-01' AND o.order_purchase_timestamp < '2018-01-01'
  AND o.order_status NOT IN ('canceled', 'unavailable');

-- IQ08 (joins and aggregation)
-- What was the total payment value by payment type for orders placed in 2017, excluding
-- canceled and unavailable orders?
SELECT p.payment_type,
       ROUND(SUM(p.payment_value), 2) AS total_payment_value
FROM workspace.olist_bronze.order_payments p
JOIN workspace.olist_bronze.orders o ON p.order_id = o.order_id
WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
  AND o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

-- IQ09 (joins and aggregation)
-- Among customer states with at least 1,000 reviews on orders placed in 2017, which 3 states
-- had the lowest average review score?
WITH state_scores AS (
  SELECT c.customer_state,
         COUNT(*) AS reviews,
         AVG(r.review_score) AS avg_score
  FROM workspace.olist_bronze.order_reviews r
  JOIN workspace.olist_bronze.orders o ON r.order_id = o.order_id
  JOIN workspace.olist_bronze.customers c ON o.customer_id = c.customer_id
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
  GROUP BY c.customer_state
)
SELECT customer_state,
       ROUND(avg_score, 2) AS avg_review_score
FROM state_scores
WHERE reviews >= 1000
ORDER BY avg_score ASC
LIMIT 3;

-- IQ10 (joins and aggregation)
-- How many orders placed in 2017 contained items from more than one seller?
WITH multi_seller_orders AS (
  SELECT i.order_id
  FROM workspace.olist_bronze.order_items i
  JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
  GROUP BY i.order_id
  HAVING COUNT(DISTINCT i.seller_id) > 1
)
SELECT COUNT(*) AS multi_seller_orders
FROM multi_seller_orders;


-- =====================================================================================
-- Metric ambiguity
-- =====================================================================================

-- IQ11 (metric ambiguity)
-- What was the average order value in January 2018?
-- Course definition: item price plus freight per order, excluding canceled and
-- unavailable orders.
WITH order_totals AS (
  SELECT o.order_id, SUM(i.price + i.freight_value) AS order_value
  FROM workspace.olist_bronze.orders o
  JOIN workspace.olist_bronze.order_items i ON o.order_id = i.order_id
  WHERE o.order_purchase_timestamp >= '2018-01-01' AND o.order_purchase_timestamp < '2018-02-01'
    AND o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY o.order_id
)
SELECT ROUND(AVG(order_value), 2) AS average_order_value
FROM order_totals;

-- IQ12 (metric ambiguity)
-- What was total revenue in the fourth quarter of 2017?
-- Course definition: revenue is item price (order_items.price), excluding freight, for
-- orders placed in the period, excluding canceled and unavailable orders.
SELECT ROUND(SUM(i.price), 2) AS revenue
FROM workspace.olist_bronze.order_items i
JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
WHERE o.order_purchase_timestamp >= '2017-10-01' AND o.order_purchase_timestamp < '2018-01-01'
  AND o.order_status NOT IN ('canceled', 'unavailable');

-- IQ13 (metric ambiguity)
-- How many customers placed an order in the first half of 2017?
-- Course definition: customers are counted with customer_unique_id (customer_id changes
-- with every order). Only orders that weren't canceled or unavailable count.
SELECT COUNT(DISTINCT c.customer_unique_id) AS customers
FROM workspace.olist_bronze.orders o
JOIN workspace.olist_bronze.customers c ON o.customer_id = c.customer_id
WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2017-07-01'
  AND o.order_status NOT IN ('canceled', 'unavailable');

-- IQ14 (metric ambiguity)
-- What was the average delivery time in 2017?
-- Course definition: calendar days from the purchase date to the customer delivery date,
-- for delivered orders (status "delivered" with a delivery date) placed in 2017.
SELECT ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 2)
         AS avg_delivery_days
FROM workspace.olist_bronze.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01';

-- IQ15 (metric ambiguity)
-- What share of orders in 2017 were paid by credit card?
-- Course definition: the percentage of orders placed in 2017 (excluding canceled and
-- unavailable orders) with at least one credit card payment. Count orders, not payment
-- rows or payment value.
WITH orders_2017 AS (
  SELECT order_id
  FROM workspace.olist_bronze.orders
  WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01'
    AND order_status NOT IN ('canceled', 'unavailable')
),
card_orders AS (
  SELECT DISTINCT order_id
  FROM workspace.olist_bronze.order_payments
  WHERE payment_type = 'credit_card'
)
SELECT ROUND(100 * COUNT(c.order_id) / COUNT(*), 2) AS pct_orders_paid_by_credit_card
FROM orders_2017 o
LEFT JOIN card_orders c ON o.order_id = c.order_id;


-- =====================================================================================
-- Time and window logic
-- =====================================================================================

-- IQ16 (time and window logic)
-- Of customers whose first order was placed between January 1 and October 31, 2017, what
-- percentage placed a second order within 90 days of their first? Count customers with
-- customer_unique_id and exclude canceled and unavailable orders.
WITH customer_orders AS (
  SELECT c.customer_unique_id, o.order_id, o.order_purchase_timestamp AS ordered_at
  FROM workspace.olist_bronze.orders o
  JOIN workspace.olist_bronze.customers c ON o.customer_id = c.customer_id
  WHERE o.order_purchase_timestamp < '2018-03-01'
    AND o.order_status NOT IN ('canceled', 'unavailable')
),
ranked AS (
  SELECT customer_unique_id, ordered_at,
         ROW_NUMBER() OVER (PARTITION BY customer_unique_id ORDER BY ordered_at, order_id) AS order_number
  FROM customer_orders
),
first_two AS (
  SELECT customer_unique_id,
         MAX(CASE WHEN order_number = 1 THEN ordered_at END) AS first_order_at,
         MAX(CASE WHEN order_number = 2 THEN ordered_at END) AS second_order_at
  FROM ranked
  GROUP BY customer_unique_id
)
SELECT ROUND(100 * AVG(CASE WHEN second_order_at < first_order_at + INTERVAL 90 DAYS THEN 1 ELSE 0 END), 2)
         AS pct_repeat_within_90_days
FROM first_two
WHERE first_order_at >= '2017-01-01' AND first_order_at < '2017-11-01';

-- IQ17 (time and window logic)
-- Between February 2017 and February 2018, which month had the largest percentage increase
-- in orders over the previous month? Count orders by purchase month, excluding canceled and
-- unavailable orders.
WITH monthly AS (
  SELECT DATE_TRUNC('MONTH', order_purchase_timestamp) AS order_month,
         COUNT(*) AS orders
  FROM workspace.olist_bronze.orders
  WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-03-01'
    AND order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
),
growth AS (
  SELECT order_month,
         100 * (orders - LAG(orders) OVER (ORDER BY order_month))
             / LAG(orders) OVER (ORDER BY order_month) AS pct_increase
  FROM monthly
)
SELECT CAST(order_month AS DATE) AS order_month,
       ROUND(pct_increase, 2) AS pct_increase
FROM growth
WHERE order_month >= '2017-02-01'
ORDER BY pct_increase DESC
LIMIT 1;

-- IQ18 (time and window logic)
-- In which month of 2017 did cumulative item revenue for the year first pass half of the
-- full-year 2017 total? Item revenue is item price excluding freight, excluding canceled
-- and unavailable orders.
WITH monthly AS (
  SELECT DATE_TRUNC('MONTH', o.order_purchase_timestamp) AS order_month,
         SUM(i.price) AS revenue
  FROM workspace.olist_bronze.order_items i
  JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
    AND o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1
),
running AS (
  SELECT order_month,
         SUM(revenue) OVER (ORDER BY order_month) AS cumulative_revenue,
         SUM(revenue) OVER () AS year_revenue
  FROM monthly
)
SELECT CAST(order_month AS DATE) AS order_month,
       ROUND(100 * cumulative_revenue / year_revenue, 2) AS cumulative_pct_of_year
FROM running
WHERE cumulative_revenue > year_revenue / 2
ORDER BY order_month
LIMIT 1;

-- IQ19 (time and window logic)
-- Of the orders placed in 2017 that were approved, what percentage were approved more than
-- 24 hours after purchase?
SELECT ROUND(100 * AVG(CASE WHEN order_approved_at > order_purchase_timestamp + INTERVAL 24 HOURS
                            THEN 1 ELSE 0 END), 2) AS pct_approved_after_24_hours
FROM workspace.olist_bronze.orders
WHERE order_approved_at IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-01-01';

-- IQ20 (time and window logic)
-- For each quarter of 2017, which product category had the highest item revenue? Item
-- revenue is item price excluding freight, excluding canceled and unavailable orders. Show
-- category names in English.
WITH quarterly AS (
  SELECT QUARTER(o.order_purchase_timestamp) AS quarter,
         COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
         SUM(i.price) AS revenue
  FROM workspace.olist_bronze.order_items i
  JOIN workspace.olist_bronze.orders o ON i.order_id = o.order_id
  JOIN workspace.olist_bronze.products p ON i.product_id = p.product_id
  LEFT JOIN workspace.olist_bronze.product_category_name_translation t
    ON p.product_category_name = t.product_category_name
  WHERE o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-01-01'
    AND o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY 1, 2
),
ranked AS (
  SELECT quarter, category, revenue,
         ROW_NUMBER() OVER (PARTITION BY quarter ORDER BY revenue DESC) AS rank_in_quarter
  FROM quarterly
)
SELECT quarter, category, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rank_in_quarter = 1
ORDER BY quarter;
