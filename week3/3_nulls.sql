-- ETM 538, Week 3 video: NULLs in filters and aggregates
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Counting NULLs
-- ---------------------------------------------------------------------

SELECT COUNT(*)                      AS reviews,
       COUNT(review_comment_title)   AS with_title,
       COUNT(review_comment_message) AS with_message
FROM order_reviews;
-- Result: 59,373 reviews; 39 with a title; 25,045 with a message.


-- ---------------------------------------------------------------------
-- = NULL finds nothing
-- ---------------------------------------------------------------------

-- Wrong: comparing to NULL is never true.
SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_message = NULL;
-- Result: 0

-- Right:
SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_message IS NULL;
-- Result: 34,328


-- ---------------------------------------------------------------------
-- NULLs drop out of comparisons
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_title <> 'Recomendo';
-- Result: 38. The 59,334 reviews with no title are dropped.

SELECT COUNT(*) AS reviews
FROM order_reviews
WHERE review_comment_title IS NULL
   OR review_comment_title <> 'Recomendo';
-- Result: 59,372


-- ---------------------------------------------------------------------
-- Aggregates skip NULLs
-- ---------------------------------------------------------------------

SELECT AVG(CASE WHEN review_score = 5 THEN 1 END)        AS without_else,
       AVG(CASE WHEN review_score = 5 THEN 1 ELSE 0 END) AS with_else
FROM order_reviews;
-- Result: without_else 1.0 (wrong); with_else about 0.565 (56.5% of reviews give five stars).


-- ---------------------------------------------------------------------
-- NULL as a group, and COALESCE
-- ---------------------------------------------------------------------

SELECT COALESCE(review_comment_title, '(no title)') AS title,
       COUNT(*) AS reviews
FROM order_reviews
GROUP BY title
ORDER BY reviews DESC
LIMIT 5;
-- Result: (no title) 59,334, then a few titles with 1 or 2 reviews each.


-- ---------------------------------------------------------------------
-- NOT IN and NULL
-- ---------------------------------------------------------------------

SELECT COUNT(*) AS sellers
FROM sellers
WHERE seller_state NOT IN ('SP');
-- Result: 1,246

SELECT COUNT(*) AS sellers
FROM sellers
WHERE seller_state NOT IN ('SP', NULL);
-- Result: 0


-- ---------------------------------------------------------------------
-- Who decides what NULL means?
-- ---------------------------------------------------------------------

SELECT review_comment_message IS NOT NULL AS has_message,
       COUNT(*) AS reviews,
       ROUND(AVG(review_score), 2) AS avg_score
FROM order_reviews
GROUP BY has_message;
-- Result: false: 34,328 reviews, average score 4.34; true: 25,045 reviews, 3.65.
