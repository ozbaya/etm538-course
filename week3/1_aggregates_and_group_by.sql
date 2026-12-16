-- ETM 538, Week 3 video: Aggregates and GROUP BY
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Summing up a whole table
-- ---------------------------------------------------------------------

SELECT COUNT(*)             AS items,
       ROUND(SUM(price), 2) AS total_price,
       ROUND(AVG(price), 2) AS avg_price,
       MIN(price)           AS min_price,
       MAX(price)           AS max_price
FROM order_items;
-- Result: 67,114 items; total price 7,999,801.97; average 119.2; minimum 1.20; maximum 6,735.00.
-- This is a sum of the price column for every item, canceled orders included. It isn't revenue.


-- ---------------------------------------------------------------------
-- Three ways to count
-- ---------------------------------------------------------------------

SELECT COUNT(*)                   AS items,
       COUNT(DISTINCT order_id)   AS orders,
       COUNT(DISTINCT product_id) AS products
FROM order_items;
-- Result: 67,114 items, 58,805 orders and 21,140 products.


-- ---------------------------------------------------------------------
-- GROUP BY: one row per group
-- ---------------------------------------------------------------------

SELECT seller_state, COUNT(*) AS sellers
FROM sellers
GROUP BY seller_state
ORDER BY sellers DESC;
-- Result: 23 rows. SP 1,849; PR 349; MG 244; SC 190; RJ 171; ...


-- ---------------------------------------------------------------------
-- The GROUP BY rule
-- ---------------------------------------------------------------------

-- This one fails on purpose: seller_city is neither grouped nor aggregated.
SELECT seller_state, seller_city, COUNT(*) AS sellers
FROM sellers
GROUP BY seller_state;
-- Result: An error: [MISSING_AGGREGATION] The non-aggregating expression "seller_city"
-- is based on columns which are not participating in the GROUP BY clause.


-- ---------------------------------------------------------------------
-- Grouping by two columns
-- ---------------------------------------------------------------------

SELECT seller_state, seller_city, COUNT(*) AS sellers
FROM sellers
GROUP BY seller_state, seller_city
ORDER BY sellers DESC
LIMIT 10;
-- Result: SP sao paulo 694; PR curitiba 124; RJ rio de janeiro 93; MG belo horizonte 66;
-- SP ribeirao preto 52; SP guarulhos 50; ...


-- ---------------------------------------------------------------------
-- Grouping after a join
-- ---------------------------------------------------------------------

SELECT t.product_category_name_english AS category,
       COUNT(*) AS products,
       ROUND(AVG(p.product_weight_g)) AS avg_weight_g
FROM products p
JOIN product_category_name_translation t
  ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
ORDER BY avg_weight_g DESC
LIMIT 10;
-- Result: furniture_mattress_and_upholstery, 10 products, 13,190 g; office_furniture, 309, 12,741;
-- kitchen_dining_laundry_garden_furniture, 94, 11,599; furniture_bedroom, 45, 9,997;
-- home_appliances_2, 90, 9,913; ...


-- ---------------------------------------------------------------------
-- Sorting groups and two shortcuts
-- ---------------------------------------------------------------------

-- Both give the same result as GROUP BY seller_state, seller_city.
SELECT seller_state, seller_city, COUNT(*) AS sellers
FROM sellers
GROUP BY 1, 2;

SELECT seller_state, seller_city, COUNT(*) AS sellers
FROM sellers
GROUP BY ALL;
