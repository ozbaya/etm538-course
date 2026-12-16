-- ETM 538, Week 2 video: Lab: the SQL editor, three-part names, default schema and exporting a .sql file
--
-- The queries from the video, in the order they appear. Follow the lab video: it shows
-- when to set the catalog and schema dropdowns.
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Three-part names
-- ---------------------------------------------------------------------

-- Run this before you set the catalog and schema dropdowns
SELECT * FROM orders LIMIT 5;
-- Result: An error: [TABLE_OR_VIEW_NOT_FOUND] The table or view orders cannot be found.

SELECT * FROM workspace.olist_bronze.orders LIMIT 5;
-- Result: Five orders.

SELECT * FROM samples.tpch.orders LIMIT 5;


-- ---------------------------------------------------------------------
-- Running one statement or all of them
-- ---------------------------------------------------------------------

-- How many orders?
SELECT COUNT(*) AS orders FROM orders;

-- How many sellers?
SELECT COUNT(*) AS sellers FROM sellers;

-- How many products?
SELECT COUNT(*) AS products FROM products;
-- Result: 59,427, 3,095 and 32,951, each in its own result tab.


-- ---------------------------------------------------------------------
-- The 1,000-row display limit
-- ---------------------------------------------------------------------

SELECT * FROM customers WHERE customer_state = 'RJ';
-- Result: 1,000 rows.

SELECT COUNT(*) AS customers FROM customers WHERE customer_state = 'RJ';
-- Result: 8,096


-- ---------------------------------------------------------------------
-- Reading error messages
-- ---------------------------------------------------------------------

-- These three are wrong on purpose
SELECT order_staus FROM orders LIMIT 5;
-- Result: An UNRESOLVED_COLUMN error that suggests order_status.

SELECT order_id, order_status, FROM orders LIMIT 5;
-- Result: A syntax error at or near FROM.

SELECT order_id order_status, order_purchase_timestamp FROM orders LIMIT 5;
-- Result: No error. Two columns: one headed order_status that holds order IDs, and the
--   timestamp.
