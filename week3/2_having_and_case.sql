-- ETM 538, Week 3 video: HAVING and CASE
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- WHERE or HAVING?
-- ---------------------------------------------------------------------

SELECT t.product_category_name_english AS category,
       COUNT(*) AS products,
       ROUND(AVG(p.product_weight_g)) AS avg_weight_g
FROM products p
JOIN product_category_name_translation t
  ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
HAVING COUNT(*) >= 50
ORDER BY avg_weight_g DESC
LIMIT 10;
-- Result: office_furniture, 309, 12,741 g; kitchen_dining_laundry_garden_furniture, 94, 11,599;
-- home_appliances_2, 90, 9,913; furniture_living_room, 156, 8,935;
-- industry_commerce_and_business, 68, 5,929; ...
-- 50 categories have at least 50 products (71 without the HAVING line).


-- ---------------------------------------------------------------------
-- HAVING with a count
-- ---------------------------------------------------------------------

SELECT seller_id, COUNT(*) AS items_sold
FROM order_items
GROUP BY seller_id
HAVING COUNT(*) >= 500
ORDER BY items_sold DESC;
-- Result: 15 sellers. The top one sold 1,467 items.


-- ---------------------------------------------------------------------
-- CASE: sorting values into bands
-- ---------------------------------------------------------------------

SELECT CASE
         WHEN price < 50  THEN '1. under 50'
         WHEN price < 100 THEN '2. 50 to 99.99'
         WHEN price < 200 THEN '3. 100 to 199.99'
         ELSE '4. 200 and up'
       END AS price_band,
       COUNT(*) AS items,
       ROUND(AVG(freight_value), 2) AS avg_freight
FROM order_items
GROUP BY price_band
ORDER BY price_band;
-- Result: under 50: 23,392 items, 14.56 average freight; 50 to 99.99: 20,361, 17.47;
-- 100 to 199.99: 15,227, 21.99; 200 and up: 8,134, 32.34.


-- ---------------------------------------------------------------------
-- Two CASE mistakes
-- ---------------------------------------------------------------------

-- Mistake 1: the WHEN lines in the wrong order. CASE stops at the first true condition.
SELECT CASE
         WHEN price < 200 THEN '3. 100 to 199.99'
         WHEN price < 100 THEN '2. 50 to 99.99'
         WHEN price < 50  THEN '1. under 50'
         ELSE '4. 200 and up'
       END AS price_band,
       COUNT(*) AS items
FROM order_items
GROUP BY price_band
ORDER BY price_band;
-- Result: two rows: 58,980 items in "100 to 199.99" and 8,134 in "200 and up".

-- Mistake 2: no ELSE. Rows that match no WHEN get NULL.
SELECT CASE
         WHEN price < 50  THEN '1. under 50'
         WHEN price < 100 THEN '2. 50 to 99.99'
         WHEN price < 200 THEN '3. 100 to 199.99'
       END AS price_band,
       COUNT(*) AS items
FROM order_items
GROUP BY price_band
ORDER BY price_band;
-- Result: the first three bands as before, plus a NULL band with 8,134 items.


-- ---------------------------------------------------------------------
-- CASE inside an aggregate
-- ---------------------------------------------------------------------

SELECT CASE
         WHEN review_score <= 2 THEN 'negative'
         WHEN review_score = 3  THEN 'neutral'
         ELSE 'positive'
       END AS sentiment,
       COUNT(*) AS reviews
FROM order_reviews
GROUP BY sentiment
ORDER BY reviews DESC;
-- Result: positive 45,091; negative 9,144; neutral 5,138.

SELECT YEAR(review_creation_date) AS review_year,
       COUNT(*) AS reviews,
       ROUND(100.0 * COUNT_IF(review_score >= 4) / COUNT(*), 1) AS positive_pct,
       ROUND(100.0 * SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS negative_pct
FROM order_reviews
GROUP BY review_year
ORDER BY review_year;
-- Result: 2016: 325 reviews, 63.7% positive, 29.5% negative;
-- 2017: 42,735, 77.7%, 13.9%; 2018: 16,313, 71.6%, 19.0%.
