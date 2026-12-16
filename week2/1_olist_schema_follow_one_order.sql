-- ETM 538, Week 2 video: Tables, keys and relationships: the Olist schema in Catalog Explorer
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Follow one order through the tables
-- ---------------------------------------------------------------------

SELECT * FROM orders         WHERE order_id = '723e462ce1ee50e024887c0b403130f3';
SELECT * FROM order_items    WHERE order_id = '723e462ce1ee50e024887c0b403130f3';
SELECT * FROM order_payments WHERE order_id = '723e462ce1ee50e024887c0b403130f3';
SELECT * FROM order_reviews  WHERE order_id = '723e462ce1ee50e024887c0b403130f3';
SELECT * FROM customers      WHERE customer_id = '1353b6db7e448ecfad1a4cd13b95f832';
-- Result: orders: one row, delivered, purchased 2018-01-06 20:03, delivered 2018-01-22.
--   order_items: two rows, 48.90 and 41.90, freight 11.50 each, the same seller.
--   order_payments: two rows, credit_card 13.80 and voucher 100.00. order_reviews: one
--   row, score 1. customers: one row, sao goncalo, RJ.
