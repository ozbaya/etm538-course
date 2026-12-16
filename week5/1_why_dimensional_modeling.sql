-- ETM 538, Week 5 video: Why dimensional modeling, and the four-step design process
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Step 2: declare the grain (the payments example)
-- ---------------------------------------------------------------------
SELECT COUNT(*)                 AS payment_rows,
       COUNT(DISTINCT order_id) AS orders_paid
FROM order_payments;
-- Result: 62,386 payment rows for 59,426 orders. The grain: one row per payment made toward an order.
