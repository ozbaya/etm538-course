-- ETM 538, Week 7 video: The metric ambiguity problem
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments hold for any load state: October 2017 is in the initial load and
-- no drop changes it.

-- ---------------------------------------------------------------------
-- October 2017 orders by status
-- ---------------------------------------------------------------------
SELECT order_status, COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-10-01'
  AND order_purchase_timestamp <  '2017-11-01'
GROUP BY order_status
ORDER BY orders DESC;
-- Result: delivered 4,478; unavailable 58; shipped 33; canceled 26; processing 20; invoiced 16 (4,631 in all).


-- ---------------------------------------------------------------------
-- Answer 1: what customers paid, every order
-- ---------------------------------------------------------------------
WITH oct AS (
  SELECT order_id, order_status
  FROM orders
  WHERE order_purchase_timestamp >= '2017-10-01'
    AND order_purchase_timestamp <  '2017-11-01'
)
SELECT COUNT(DISTINCT o.order_id)                                  AS orders,
       ROUND(SUM(p.payment_value), 2)                              AS total_paid,
       ROUND(SUM(p.payment_value) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM oct o
JOIN order_payments p ON o.order_id = p.order_id;
-- Result: 4,631 orders; 779,677.88; AOV 168.36.


-- ---------------------------------------------------------------------
-- Answer 2: what the items cost, every order
-- ---------------------------------------------------------------------
WITH oct AS (
  SELECT order_id, order_status
  FROM orders
  WHERE order_purchase_timestamp >= '2017-10-01'
    AND order_purchase_timestamp <  '2017-11-01'
)
SELECT COUNT(DISTINCT o.order_id)                          AS orders,
       ROUND(SUM(i.price), 2)                              AS item_total,
       ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM oct o
JOIN order_items i ON o.order_id = i.order_id;
-- Result: 4,568 orders; 664,219.43; AOV 145.41.


-- ---------------------------------------------------------------------
-- Answer 3: items plus freight, without canceled or unavailable orders
-- ---------------------------------------------------------------------
WITH oct AS (
  SELECT order_id, order_status
  FROM orders
  WHERE order_purchase_timestamp >= '2017-10-01'
    AND order_purchase_timestamp <  '2017-11-01'
)
SELECT COUNT(DISTINCT o.order_id)                                          AS orders,
       ROUND(SUM(i.price + i.freight_value), 2)                            AS item_and_freight_total,
       ROUND(SUM(i.price + i.freight_value) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM oct o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');
-- Result: 4,547 orders; 764,756.03; AOV 168.19.


-- ---------------------------------------------------------------------
-- Answer 4: item price, delivered orders only
-- ---------------------------------------------------------------------
WITH oct AS (
  SELECT order_id, order_status
  FROM orders
  WHERE order_purchase_timestamp >= '2017-10-01'
    AND order_purchase_timestamp <  '2017-11-01'
)
SELECT COUNT(DISTINCT o.order_id)                          AS orders,
       ROUND(SUM(i.price), 2)                              AS item_total,
       ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM oct o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';
-- Result: 4,478 orders; 648,247.65; AOV 144.76.
