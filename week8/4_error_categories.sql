-- ETM 538, Week 8 video: Error analysis with six categories
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments hold for any load state: every query uses 2017.

-- ---------------------------------------------------------------------
-- Schema understanding: the wrong table or column
-- ---------------------------------------------------------------------
-- What a model might write for "revenue in November 2017"
SELECT ROUND(SUM(p.payment_value), 2) AS revenue
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 1,194,882.80: payments, which include freight and installment interest.

-- The course definition: item price, excluding canceled and unavailable orders
SELECT ROUND(SUM(i.price), 2) AS revenue
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 1,003,862.14.


-- ---------------------------------------------------------------------
-- Join and aggregation errors: the fan-out from Week 3
-- ---------------------------------------------------------------------
SELECT COUNT(i.order_item_id)         AS items,
       ROUND(SUM(p.payment_value), 2) AS total_paid
FROM orders o
JOIN order_items i    ON o.order_id = i.order_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp >= '2017-11-01'
  AND o.order_purchase_timestamp <  '2017-12-01';
-- Result: 9,016 items and 1,583,869.01 paid. Right: 8,665 items and 1,194,882.80 (week3/4_fan_out_trap.sql).


-- Metric ambiguity: see week7/1_metric_ambiguity.sql (four answers to average order value).

-- ---------------------------------------------------------------------
-- Incorrect filters
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp BETWEEN '2017-11-01' AND '2017-11-30';
-- Result: 7,277. Right: 7,544. BETWEEN stops at midnight on November 30.

SELECT COUNT(*) AS orders
FROM orders
WHERE order_status = 'Delivered';
-- Result: 0. The data stores the status as 'delivered'.


-- ---------------------------------------------------------------------
-- Temporal logic: which date does "orders in December" mean?
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-12-01'
  AND order_purchase_timestamp <  '2018-01-01';
-- Result: 5,673 orders placed in December 2017.

SELECT COUNT(*) AS orders
FROM orders
WHERE order_delivered_customer_date >= '2017-12-01'
  AND order_delivered_customer_date <  '2018-01-01';
-- Result: 7,205 orders delivered in December 2017.
