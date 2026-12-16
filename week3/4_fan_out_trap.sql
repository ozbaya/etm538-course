-- ETM 538, Week 3 video: The fan-out trap: orders, items and payments
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- One order, four rows
-- ---------------------------------------------------------------------

SELECT i.order_item_id, i.price, p.payment_type, p.payment_value
FROM order_items i
JOIN order_payments p ON i.order_id = p.order_id
WHERE i.order_id = '723e462ce1ee50e024887c0b403130f3'
ORDER BY i.order_item_id, p.payment_type;
-- Result: 4 rows. Two items (48.90 and 41.90) times two payments (13.80 card, 100.00 voucher).
-- Summing these rows doubles both the item prices and the payments.


-- ---------------------------------------------------------------------
-- What one row means in each table
-- ---------------------------------------------------------------------

SELECT 'order_items' AS table_name, COUNT(*) AS rows_in_table, COUNT(DISTINCT order_id) AS orders FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*), COUNT(DISTINCT order_id) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*), COUNT(DISTINCT order_id) FROM order_reviews;
-- Result: order_items 67,114 rows, 58,805 orders; order_payments 62,386, 59,426;
-- order_reviews 59,373, 58,911.


-- ---------------------------------------------------------------------
-- The November question: the honest numbers, one table at a time
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-11-01'
  AND order_purchase_timestamp <  '2017-12-01';
-- Result: 7,544

SELECT COUNT(*) AS payment_rows, ROUND(SUM(p.payment_value), 2) AS total_paid
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 7,863 payment rows; 1,194,882.80 total paid.

SELECT COUNT(*) AS items
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 8,665


-- ---------------------------------------------------------------------
-- The November question in one query: wrong
-- ---------------------------------------------------------------------

SELECT COUNT(*)                       AS items,
       ROUND(SUM(p.payment_value), 2) AS total_paid
FROM orders o
JOIN order_items i    ON o.order_id = i.order_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: items 9,016 (should be 8,665); total_paid 1,583,869.01 (should be 1,194,882.80).


-- ---------------------------------------------------------------------
-- Two fixes that don't work
-- ---------------------------------------------------------------------

SELECT COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items i    ON o.order_id = i.order_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 7,451. DISTINCT fixes a count of keys, but the inner join to items
-- dropped the 93 November orders that have no items.

SELECT ROUND(SUM(DISTINCT p.payment_value), 2) AS total_paid
FROM orders o
JOIN order_items i    ON o.order_id = i.order_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 855,992.13, far too low: payments of the same amount count only once.


-- ---------------------------------------------------------------------
-- The fix: one row per order, then join
-- ---------------------------------------------------------------------

WITH nov_orders AS (
  SELECT order_id
  FROM orders
  WHERE order_purchase_timestamp >= '2017-11-01'
    AND order_purchase_timestamp <  '2017-12-01'
),
items_per_order AS (
  SELECT order_id, COUNT(*) AS items
  FROM order_items
  GROUP BY order_id
),
paid_per_order AS (
  SELECT order_id, SUM(payment_value) AS paid
  FROM order_payments
  GROUP BY order_id
)
SELECT COUNT(*)              AS orders,
       SUM(i.items)          AS items,
       ROUND(SUM(p.paid), 2) AS total_paid
FROM nov_orders n
LEFT JOIN items_per_order i ON n.order_id = i.order_id
LEFT JOIN paid_per_order p  ON n.order_id = p.order_id;
-- Result: 7,544 orders; 8,665 items; 1,194,882.80 total paid. All match the single-table queries.
