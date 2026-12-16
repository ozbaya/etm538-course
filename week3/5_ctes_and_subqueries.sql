-- ETM 538, Week 3 video: CTEs and subqueries
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- A subquery that returns one value
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS items_above_avg
FROM order_items
WHERE price > (SELECT AVG(price) FROM order_items);
-- Result: 19,980

-- The same idea with the rounded average typed in:
SELECT COUNT(*) AS items_above_avg
FROM order_items
WHERE price > 119.2;
-- Result: 19,976. Four items cost exactly 119.20, which is above the true average (119.197...).


-- ---------------------------------------------------------------------
-- A subquery that returns a list
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS orders,
       COUNT_IF(order_status = 'delivered') AS delivered
FROM orders
WHERE order_id IN (SELECT order_id FROM order_items WHERE price > 1000);
-- Result: 472 orders; 450 delivered.


-- ---------------------------------------------------------------------
-- A subquery in FROM
-- ---------------------------------------------------------------------

SELECT items_in_order, COUNT(*) AS orders
FROM (
  SELECT order_id, COUNT(*) AS items_in_order
  FROM order_items
  GROUP BY order_id
) AS order_sizes
GROUP BY items_in_order
ORDER BY items_in_order;
-- Result: 1 item: 52,952 orders; 2: 4,501; 3: 779; 4: 323; 5: 117; ... one order has 21 items.


-- ---------------------------------------------------------------------
-- The same thing as a CTE
-- ---------------------------------------------------------------------

WITH order_sizes AS (
  SELECT order_id, COUNT(*) AS items_in_order
  FROM order_items
  GROUP BY order_id
)
SELECT items_in_order, COUNT(*) AS orders
FROM order_sizes
GROUP BY items_in_order
ORDER BY items_in_order;
-- Result: the same as the subquery version.


-- ---------------------------------------------------------------------
-- Several steps in a row
-- ---------------------------------------------------------------------

WITH order_sizes AS (
  SELECT order_id, COUNT(*) AS items_in_order
  FROM order_items
  GROUP BY order_id
),
size_groups AS (
  SELECT order_id,
         CASE WHEN items_in_order = 1 THEN '1 item'
              WHEN items_in_order = 2 THEN '2 items'
              ELSE '3 or more'
         END AS order_size
  FROM order_sizes
)
SELECT order_size,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_sizes), 1) AS pct_of_orders
FROM size_groups
GROUP BY order_size
ORDER BY order_size;
-- Result: 1 item: 52,952 (90.0%); 2 items: 4,501 (7.7%); 3 or more: 1,352 (2.3%).


-- ---------------------------------------------------------------------
-- Checking a CTE one step at a time
-- ---------------------------------------------------------------------

-- Keep the WITH part and look at one step instead of the final result.
WITH order_sizes AS (
  SELECT order_id, COUNT(*) AS items_in_order
  FROM order_items
  GROUP BY order_id
),
size_groups AS (
  SELECT order_id,
         CASE WHEN items_in_order = 1 THEN '1 item'
              WHEN items_in_order = 2 THEN '2 items'
              ELSE '3 or more'
         END AS order_size
  FROM order_sizes
)
SELECT * FROM size_groups LIMIT 10;
