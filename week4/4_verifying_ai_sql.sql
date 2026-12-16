-- ETM 538, Week 4 video: Verifying AI-written SQL with Genie Code: the checklist
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- The query we'll check (it has four mistakes)
-- ---------------------------------------------------------------------
-- Question: in 2017, what was the average review score for orders with more than one item,
-- compared with single-item orders?
SELECT CASE WHEN i.order_item_id > 1 THEN 'multiple items'
            ELSE 'single item' END AS order_type,
       ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN order_items i   ON o.order_id = i.order_id
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_purchase_timestamp BETWEEN '2017-01-01' AND '2017-12-31'
GROUP BY 1;
-- Result: multiple items 3.6; single item 4.11. Both wrong.


-- ---------------------------------------------------------------------
-- Step 3: check the grain
-- ---------------------------------------------------------------------
SELECT CASE WHEN i.order_item_id > 1 THEN 'multiple items'
            ELSE 'single item' END AS order_type,
       COUNT(*)                   AS row_count,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN order_items i   ON o.order_id = i.order_id
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_purchase_timestamp BETWEEN '2017-01-01' AND '2017-12-31'
GROUP BY 1;
-- Result: multiple items: 6,255 rows, 4,386 orders; single item: 44,460 rows, 44,132 orders.
-- More rows than orders, and nearly every order is in "single item".


-- ---------------------------------------------------------------------
-- Step 4: check the filters
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS orders_on_dec_31
FROM orders
WHERE order_purchase_timestamp >= '2017-12-31'
  AND order_purchase_timestamp <  '2018-01-01';
-- Result: 74 orders that BETWEEN '2017-01-01' AND '2017-12-31' leaves out.


-- ---------------------------------------------------------------------
-- Step 6: reconcile to known totals
-- ---------------------------------------------------------------------
WITH orders_2017 AS (
  SELECT order_id
  FROM orders
  WHERE order_purchase_timestamp >= '2017-01-01'
    AND order_purchase_timestamp <  '2018-01-01'
)
SELECT COUNT(*) AS orders_2017,
       COUNT_IF(order_id IN (SELECT order_id FROM order_items))   AS with_items,
       COUNT_IF(order_id IN (SELECT order_id FROM order_reviews)) AS with_review
FROM orders_2017;
-- Result: 45,101 orders; 44,579 with items; 44,714 with a review. 44,205 have both.


-- ---------------------------------------------------------------------
-- Step 7: spot-check one case by hand
-- ---------------------------------------------------------------------
SELECT CASE WHEN i.order_item_id > 1 THEN 'multiple items'
            ELSE 'single item' END AS order_type,
       r.review_score
FROM orders o
JOIN order_items i   ON o.order_id = i.order_id
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_id = '0a77b770428bccbea7f9dbf8aec5d6ae'
ORDER BY i.order_item_id;
-- Result: 4 rows for one order with 4 items and one review (score 2): counted once as
-- "single item" and three times as "multiple items".


-- ---------------------------------------------------------------------
-- The fixed query
-- ---------------------------------------------------------------------
WITH orders_2017 AS (
  SELECT order_id
  FROM orders
  WHERE order_purchase_timestamp >= '2017-01-01'
    AND order_purchase_timestamp <  '2018-01-01'
),
items_per_order AS (
  SELECT order_id, COUNT(*) AS items
  FROM order_items
  GROUP BY order_id
),
latest_review AS (
  SELECT order_id, review_score
  FROM order_reviews
  QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id
                             ORDER BY review_creation_date DESC, review_answer_timestamp DESC) = 1
)
SELECT CASE WHEN i.items > 1 THEN 'multiple items' ELSE 'single item' END AS order_type,
       COUNT(*) AS orders,
       ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders_2017 o
JOIN items_per_order i ON o.order_id = i.order_id
JOIN latest_review r   ON o.order_id = r.order_id
GROUP BY 1
ORDER BY 1;
-- Result: multiple items: 4,389 orders, 3.67; single item: 39,816 orders, 4.16.
-- 4,389 + 39,816 = 44,205, which matches the reconciliation.
