-- ETM 538, Week 5 video: Grain and fact types
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Three grains in the same data
-- ---------------------------------------------------------------------
SELECT 'orders' AS grain, COUNT(*) AS rows_in_table FROM orders
UNION ALL
SELECT 'order items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM order_payments;
-- Result: orders 59,427; order items 67,114; payments 62,386.


-- ---------------------------------------------------------------------
-- Periodic snapshots: what a category-by-month snapshot would hold
-- ---------------------------------------------------------------------
SELECT DATE_TRUNC('MONTH', o.order_purchase_timestamp) AS sales_month,
       COUNT(*)               AS items_sold,
       ROUND(SUM(i.price), 2) AS item_price_total
FROM order_items i
JOIN orders o   ON i.order_id = o.order_id
JOIN products p ON i.product_id = p.product_id
WHERE p.product_category_name = 'ferramentas_jardim'   -- garden tools
  AND o.order_purchase_timestamp >= '2017-09-01'
  AND o.order_purchase_timestamp <  '2018-01-01'
GROUP BY ALL
ORDER BY sales_month;
-- Result: Sep 2017: 225 items, 22,507.23; Oct: 281, 25,978.74; Nov: 550, 45,972.18; Dec: 325, 27,689.69.


-- ---------------------------------------------------------------------
-- Accumulating snapshots: one order's lifecycle
-- ---------------------------------------------------------------------
SELECT order_purchase_timestamp,
       order_approved_at,
       order_delivered_carrier_date,
       order_delivered_customer_date,
       order_estimated_delivery_date
FROM orders
WHERE order_id = '723e462ce1ee50e024887c0b403130f3';
-- Result: purchased 2018-01-06 20:03; approved 20:17 the same day; handed to the carrier 2018-01-10;
-- delivered 2018-01-22; estimated 2018-02-08.
