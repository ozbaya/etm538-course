-- ETM 538, Week 2 video: Inner joins
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Your first join
-- ---------------------------------------------------------------------

SELECT order_items.order_id, order_items.price,
       sellers.seller_city, sellers.seller_state
FROM order_items
JOIN sellers ON order_items.seller_id = sellers.seller_id
LIMIT 10;

SELECT COUNT(*) AS rows_after_join
FROM order_items
JOIN sellers ON order_items.seller_id = sellers.seller_id;
-- Result: 67,114, the same as the order_items table.


-- ---------------------------------------------------------------------
-- Aliases and ambiguous columns
-- ---------------------------------------------------------------------

SELECT i.order_id, i.price, s.seller_city, s.seller_state
FROM order_items i
JOIN sellers s ON i.seller_id = s.seller_id
LIMIT 10;

-- This one fails on purpose. Fix it by writing o.order_id.
SELECT order_id, order_status, price
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
LIMIT 10;
-- Result: An error: [AMBIGUOUS_REFERENCE] Reference order_id is ambiguous.


-- ---------------------------------------------------------------------
-- A join through a lookup table
-- ---------------------------------------------------------------------

SELECT i.order_id, i.order_item_id, p.product_category_name,
       t.product_category_name_english
FROM order_items i
JOIN products p ON i.product_id = p.product_id
JOIN product_category_name_translation t
  ON p.product_category_name = t.product_category_name
WHERE i.order_id = '723e462ce1ee50e024887c0b403130f3';
-- Result: Two rows: bebes and baby, then cool_stuff and cool_stuff.


-- ---------------------------------------------------------------------
-- Joining four tables
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS orders
FROM orders o
WHERE o.order_purchase_timestamp >= '2018-02-01'
  AND o.order_purchase_timestamp <  '2018-02-02';
-- Result: 232

SELECT o.order_id, i.order_item_id, s.seller_state, c.customer_state,
       i.price, i.freight_value
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
JOIN sellers s     ON i.seller_id = s.seller_id
JOIN customers c   ON o.customer_id = c.customer_id
WHERE o.order_purchase_timestamp >= '2018-02-01'
  AND o.order_purchase_timestamp <  '2018-02-02';
-- Result: 268 rows.

-- The same query with the two filters for the question added
SELECT o.order_id, i.order_item_id, s.seller_state, c.customer_state,
       i.price, i.freight_value
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
JOIN sellers s     ON i.seller_id = s.seller_id
JOIN customers c   ON o.customer_id = c.customer_id
WHERE o.order_purchase_timestamp >= '2018-02-01'
  AND o.order_purchase_timestamp <  '2018-02-02'
  AND s.seller_state = 'SP'
  AND c.customer_state <> 'SP';
-- Result: 108 rows.


-- ---------------------------------------------------------------------
-- What a join does to row counts
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS rows_after_join,
       COUNT(DISTINCT o.order_id) AS orders_after_join
FROM orders o
JOIN order_items i ON o.order_id = i.order_id;
-- Result: 67,114 and 58,805.


-- ---------------------------------------------------------------------
-- Joining on the wrong column
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS rows_after_join
FROM orders o
JOIN customers c ON o.customer_id = c.customer_unique_id;
-- Result: 0


-- ---------------------------------------------------------------------
-- Joining on a column that isn't a key
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS customers
FROM customers;

SELECT COUNT(*) AS rows_after_join
FROM customers c
JOIN geolocation g ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;
-- Result: 59,427, then 9,078,534.
