-- ETM 538, Week 4 video: Window functions I: ROW_NUMBER, RANK, deduplication and QUALIFY
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Aggregates collapse, windows don't
-- ---------------------------------------------------------------------
SELECT order_id, review_score,
       COUNT(*) OVER (PARTITION BY order_id) AS reviews_for_order
FROM order_reviews
WHERE order_id = 'c88b1d1b157a9999ce368f218a407141';
-- Result: three rows, scores 3, 5 and 5, each with reviews_for_order 3.


-- ---------------------------------------------------------------------
-- Numbering rows: ROW_NUMBER
-- ---------------------------------------------------------------------
SELECT order_item_id, price,
       ROW_NUMBER() OVER (ORDER BY price DESC) AS price_position
FROM order_items
WHERE order_id = '0245631f7bd55dbee7c6b441629bba94';
-- Result: 329.90 is 1, 279.90 is 2, then two items at 119.90 numbered 3 and 4
-- (in no particular order: on a tie, ROW_NUMBER picks one).


-- ---------------------------------------------------------------------
-- Ties: ROW_NUMBER, RANK and DENSE_RANK
-- ---------------------------------------------------------------------
WITH product_sales AS (
  SELECT i.product_id, COUNT(*) AS items_sold
  FROM order_items i
  JOIN products p ON i.product_id = p.product_id
  WHERE p.product_category_name = 'ferramentas_jardim'   -- garden tools
  GROUP BY i.product_id
)
SELECT product_id, items_sold,
       ROW_NUMBER() OVER (ORDER BY items_sold DESC) AS row_num,
       RANK()       OVER (ORDER BY items_sold DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY items_sold DESC) AS dense_rnk
FROM product_sales
ORDER BY items_sold DESC
LIMIT 6;
-- Result: items_sold 327, 287, 285, 285, 117, 111.
-- row_num 1 to 6; rnk 1, 2, 3, 3, 5, 6; dense_rnk 1, 2, 3, 3, 4, 5.


-- ---------------------------------------------------------------------
-- Top N per group, and QUALIFY
-- ---------------------------------------------------------------------
WITH product_sales AS (
  SELECT t.product_category_name_english AS category,
         i.product_id,
         COUNT(*) AS items_sold
  FROM order_items i
  JOIN products p ON i.product_id = p.product_id
  JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
  GROUP BY t.product_category_name_english, i.product_id
),
ranked AS (
  SELECT category, product_id, items_sold,
         RANK() OVER (PARTITION BY category ORDER BY items_sold DESC) AS sales_rank
  FROM product_sales
)
SELECT category, product_id, items_sold, sales_rank
FROM ranked
WHERE sales_rank <= 3
  AND category IN ('bed_bath_table', 'garden_tools', 'health_beauty')
ORDER BY category, sales_rank;
-- Result: 10 rows: bed_bath_table 399, 154, 108; garden_tools 327, 287, 285, 285 (a tie for third);
-- health_beauty 258, 195, 184.

-- The same query with QUALIFY instead of the extra CTE.
WITH product_sales AS (
  SELECT t.product_category_name_english AS category,
         i.product_id,
         COUNT(*) AS items_sold
  FROM order_items i
  JOIN products p ON i.product_id = p.product_id
  JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
  GROUP BY t.product_category_name_english, i.product_id
)
SELECT category, product_id, items_sold,
       RANK() OVER (PARTITION BY category ORDER BY items_sold DESC) AS sales_rank
FROM product_sales
WHERE category IN ('bed_bath_table', 'garden_tools', 'health_beauty')
QUALIFY sales_rank <= 3
ORDER BY category, sales_rank;
-- Result: the same 10 rows.


-- ---------------------------------------------------------------------
-- Deduplication: one review per order
-- ---------------------------------------------------------------------
SELECT review_id, review_score, review_creation_date, review_answer_timestamp,
       ROW_NUMBER() OVER (
         PARTITION BY order_id
         ORDER BY review_creation_date DESC, review_answer_timestamp DESC
       ) AS rn
FROM order_reviews
WHERE order_id = 'c88b1d1b157a9999ce368f218a407141';
-- Result: three rows. rn 1 is the score-3 review created July 22, 2017 (answered 13:41:07).

-- Keep the most recent review for every order. The second sort column breaks ties.
WITH latest_review AS (
  SELECT *
  FROM order_reviews
  QUALIFY ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_creation_date DESC, review_answer_timestamp DESC
          ) = 1
)
SELECT COUNT(*) AS reviews_kept
FROM latest_review;
-- Result: 58,911: one review per order (the table has 59,373 rows).
