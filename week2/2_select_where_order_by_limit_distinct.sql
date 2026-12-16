-- ETM 538, Week 2 video: SELECT, WHERE, ORDER BY, LIMIT and DISTINCT
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- SELECT and FROM
-- ---------------------------------------------------------------------

SELECT *
FROM orders
LIMIT 5;

SELECT order_id, order_status, order_purchase_timestamp
FROM orders
LIMIT 5;

SELECT order_id, order_item_id, price, freight_value,
       price + freight_value AS item_total
FROM order_items
LIMIT 5;


-- ---------------------------------------------------------------------
-- ORDER BY and LIMIT
-- ---------------------------------------------------------------------

SELECT order_id, order_status, order_purchase_timestamp
FROM orders
ORDER BY order_purchase_timestamp DESC
LIMIT 5;
-- Result: The latest order: 2018-02-28 23:57:55.

SELECT order_id, order_item_id, price, freight_value
FROM order_items
ORDER BY price DESC
LIMIT 10;
-- Result: Top price 6,735.00, then 6,499.00 and 4,799.00.


-- ---------------------------------------------------------------------
-- WHERE: numbers, text and counting
-- ---------------------------------------------------------------------

SELECT order_id, order_item_id, price, freight_value
FROM order_items
WHERE price > 1000
ORDER BY price DESC;
-- Result: 487 rows.

SELECT COUNT(*) AS items
FROM order_items
WHERE freight_value > price;
-- Result: 2,359

SELECT COUNT(*) AS orders
FROM orders
WHERE order_status = 'shipped';
-- Result: 670

SELECT COUNT(*) AS orders
FROM orders
WHERE order_status = 'Shipped';
-- Result: 0


-- ---------------------------------------------------------------------
-- AND, OR and parentheses
-- ---------------------------------------------------------------------

-- Wrong on purpose: AND is evaluated before OR
SELECT COUNT(*) AS orders
FROM orders
WHERE order_status = 'shipped' OR order_status = 'invoiced'
  AND order_purchase_timestamp >= '2018-02-01'
  AND order_purchase_timestamp <  '2018-03-01';
-- Result: 676

SELECT COUNT(*) AS orders
FROM orders
WHERE (order_status = 'shipped' OR order_status = 'invoiced')
  AND order_purchase_timestamp >= '2018-02-01'
  AND order_purchase_timestamp <  '2018-03-01';
-- Result: 63

SELECT COUNT(*) AS orders
FROM orders
WHERE order_status IN ('shipped', 'invoiced')
  AND order_purchase_timestamp >= '2018-02-01'
  AND order_purchase_timestamp <  '2018-03-01';
-- Result: 63


-- ---------------------------------------------------------------------
-- Dates and timestamps
-- ---------------------------------------------------------------------

-- Wrong on purpose: BETWEEN stops at midnight on February 7
SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp BETWEEN '2018-02-01' AND '2018-02-07';
-- Result: 1,377

SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2018-02-01'
  AND order_purchase_timestamp <  '2018-02-08';
-- Result: 1,625


-- ---------------------------------------------------------------------
-- A first look at NULL
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_message = NULL;  -- never matches anything
-- Result: 0

SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_message IS NULL;
-- Result: 34,328


-- ---------------------------------------------------------------------
-- DISTINCT
-- ---------------------------------------------------------------------

SELECT DISTINCT order_status
FROM orders
ORDER BY order_status;
-- Result: 8 rows: approved, canceled, created, delivered, invoiced, processing,
--   shipped, unavailable.

SELECT DISTINCT customer_state, customer_city
FROM customers
WHERE customer_state = 'AC'
ORDER BY customer_city;
-- Result: 8 rows, from brasileia to xapuri.

SELECT COUNT(*) AS customer_rows,
       COUNT(DISTINCT customer_state) AS states
FROM customers;
-- Result: 59,427 and 27
