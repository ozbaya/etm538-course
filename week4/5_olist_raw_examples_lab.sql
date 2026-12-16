-- ETM 538, Week 4 lab video: Olist Raw + Examples, instructions and example SQL, checkpoint 2
--
-- The demo instructions and the example query from the video. They're the instructor's,
-- shown to explain the steps. Homework 4 asks for instructions and example SQL you write
-- yourself, so don't paste these into your space.
--
-- The rule: an example may teach a definition or a pattern. It may not answer a golden
-- question or one of your track questions, or a close variant (the same question with
-- other dates).

-- ---------------------------------------------------------------------
-- Demo text instructions (Configure > Instructions > Text)
-- ---------------------------------------------------------------------
-- 1. A customer is a person, identified by customers.customer_unique_id. customer_id is
--    created for each order, so never count customers with customer_id.
-- 2. Dates in questions refer to the purchase date, orders.order_purchase_timestamp,
--    unless the question says otherwise. Filter date ranges with >= the first day and
--    < the day after the last day.

-- ---------------------------------------------------------------------
-- Demo example query (Configure > Instructions > SQL Queries)
-- ---------------------------------------------------------------------
-- Question: How many items were sold in each product category? Show English category names.
SELECT t.product_category_name_english AS category,
       COUNT(*) AS items_sold
FROM workspace.olist_bronze.order_items i
JOIN workspace.olist_bronze.products p
  ON i.product_id = p.product_id
JOIN workspace.olist_bronze.product_category_name_translation t
  ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
ORDER BY items_sold DESC;
-- Result: 71 categories. bed_bath_table 6,769; sports_leisure 5,419; furniture_decor 5,262; ...
