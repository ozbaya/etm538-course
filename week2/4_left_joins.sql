-- ETM 538, Week 2 video: Left joins and finding missing matches
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- LEFT JOIN keeps every row on the left
-- ---------------------------------------------------------------------

SELECT o.order_id, o.order_status, i.order_item_id, i.price
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
ORDER BY i.order_item_id
LIMIT 20;
-- Result: The first rows have empty order_item_id and price.

SELECT COUNT(*) AS rows_after_join,
       COUNT(DISTINCT o.order_id) AS orders_after_join
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id;
-- Result: 67,736 and 59,427.


-- ---------------------------------------------------------------------
-- Finding missing matches
-- ---------------------------------------------------------------------

SELECT o.order_id, o.order_status, o.order_purchase_timestamp
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL
ORDER BY o.order_status;
-- Result: 622 rows.

SELECT DISTINCT o.order_status
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL;
-- Result: canceled, created, invoiced, shipped, unavailable.


-- ---------------------------------------------------------------------
-- Two more checks: payments and customers
-- ---------------------------------------------------------------------

SELECT o.order_id, o.order_status, o.order_purchase_timestamp
FROM orders o
LEFT JOIN order_payments p ON o.order_id = p.order_id
WHERE p.order_id IS NULL;
-- Result: 1 row: a delivered order from September 15, 2016.

SELECT COUNT(*) AS customers_without_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
-- Result: 0


-- ---------------------------------------------------------------------
-- The WHERE trap
-- ---------------------------------------------------------------------

-- Wrong on purpose: the price filter in WHERE drops the unmatched orders
SELECT o.order_id, i.order_item_id, i.price
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_purchase_timestamp >= '2018-02-01'
  AND o.order_purchase_timestamp <  '2018-02-02'
  AND i.price > 100;
-- Result: 87 rows, every one with a price over 100.

SELECT o.order_id, i.order_item_id, i.price
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id AND i.price > 100
WHERE o.order_purchase_timestamp >= '2018-02-01'
  AND o.order_purchase_timestamp <  '2018-02-02';
-- Result: 240 rows. Some have an empty item number and price.


-- ---------------------------------------------------------------------
-- Once you go left, stay left
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS rows_after_join
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
JOIN products p ON i.product_id = p.product_id;
-- Result: 67,114

-- Fixed: left join all the way through
SELECT COUNT(*) AS rows_after_join
FROM orders o
LEFT JOIN order_items i ON o.order_id = i.order_id
LEFT JOIN products p ON i.product_id = p.product_id;
-- Result: 67,736


-- ---------------------------------------------------------------------
-- Which table goes on the left
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS rows_after_join
FROM order_items i
LEFT JOIN orders o ON i.order_id = o.order_id;
-- Result: 67,114
