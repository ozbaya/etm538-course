-- ETM 538, Week 7 video: Handling a bad batch with Delta time travel
--
-- Run these after loading Drop 2. The "Result" comments show what Drop 2 on top of Drop 1
-- returns.
-- These read the bronze tables, so there's nothing to replace.
-- Run one statement at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter
-- (Windows).

-- ---------------------------------------------------------------------
-- Load Drop 2
-- ---------------------------------------------------------------------
-- Upload the five Drop 2 files to landing/drop2, then run week1/02_load_bronze.sql.
-- Result: orders 18,991 rows inserted; order_items 21,424; order_payments 19,644; order_reviews 18,922;
-- customers 18,991; the other tables 0. Totals: orders 99,441; order_items 112,655.


-- ---------------------------------------------------------------------
-- The table's history
-- ---------------------------------------------------------------------
DESCRIBE HISTORY workspace.olist_bronze.orders;
-- Result: newest first: version 3 COPY INTO (Drop 2), 2 COPY INTO (Drop 1), 1 COPY INTO (initial load),
-- 0 CREATE TABLE. Your numbers can differ: use the version just before the Drop 2 load below.


-- ---------------------------------------------------------------------
-- Before and after with time travel
-- ---------------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM workspace.olist_bronze.orders VERSION AS OF 2) AS orders_before_drop2,
       (SELECT COUNT(*) FROM workspace.olist_bronze.orders)                 AS orders_now;
-- Result: 80,450 before; 99,441 now.


-- ---------------------------------------------------------------------
-- Only the rows Drop 2 added
-- ---------------------------------------------------------------------
SELECT order_status, COUNT(*) AS orders
FROM (
  SELECT * FROM workspace.olist_bronze.orders
  EXCEPT
  SELECT * FROM workspace.olist_bronze.orders VERSION AS OF 2
)
GROUP BY order_status
ORDER BY orders DESC;
-- Result: delivered 18,606; canceled 162; shipped 151; invoiced 39; unavailable 29; refund_requested 3;
-- processing 1.


-- ---------------------------------------------------------------------
-- Duplicate order items
-- ---------------------------------------------------------------------
SELECT order_id, order_item_id, COUNT(*) AS copies
FROM workspace.olist_bronze.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
ORDER BY order_id;
-- Result: 5 rows, each with 2 copies. Before Drop 2 (add VERSION AS OF 2 after the table name), no rows.

SELECT order_item_id, product_id, price, freight_value
FROM workspace.olist_bronze.order_items
WHERE order_id = '69840aae60642aee7093192b37961c08'
ORDER BY order_item_id;
-- Result: 7 rows for items 1 to 6: item 6 appears twice. The prices add up to 2,120.00 instead of 1,800.00.
