-- ETM 538, Week 9 video: Lab: classifying the Amazon review sample with ai_classify
--
-- Homework 9 starter (artifact C11). Upload amazon_reviews_sample.parquet (Canvas, Files >
-- Course data) to a folder named amazon in your landing volume first.
-- Every ai_classify row is a model call: start with the 50-review sample, then run the
-- batches. The label list and definitions are the course's fixed list: don't change them,
-- so the class's results can be compared.
-- Run one statement at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).

-- ---------------------------------------------------------------------
-- Load the sample
-- ---------------------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS workspace.week9;
CREATE TABLE IF NOT EXISTS workspace.week9.amazon_reviews;
COPY INTO workspace.week9.amazon_reviews
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = 'amazon/amazon_reviews_sample.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');
-- Result: 2,000 rows inserted.

SELECT rating, COUNT(*) AS reviews
FROM workspace.week9.amazon_reviews
GROUP BY rating
ORDER BY rating;
-- Result: 1 star 325; 2 stars 145; 3 stars 181; 4 stars 224; 5 stars 1,125.

-- ---------------------------------------------------------------------
-- Your hand labels for reviews 1 to 50 (Homework 9 task 2)
-- ---------------------------------------------------------------------
-- Read each review and pick one label using the definitions in the ai_classify call below.
-- Label all 50 before you look at the AI's labels.
SELECT review_id, rating, review_title, review_text
FROM workspace.week9.amazon_reviews
WHERE review_id <= 50
ORDER BY review_id;

CREATE OR REPLACE TABLE workspace.week9.hand_labels (review_id BIGINT, my_label STRING);
INSERT INTO workspace.week9.hand_labels VALUES
  (1, 'replace with your label'),
  (2, 'replace with your label');
-- ...and so on, one row per review, up to review 50.

-- ---------------------------------------------------------------------
-- Sample first: classify reviews 1 to 50. Time this query.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE workspace.week9.ai_labels_sample AS
SELECT review_id,
       ai_classify(
         review_text,
         '{"did not work as described": "The product did not do what it claims, such as no effect, did not hold or did not last, without being broken",
   "poor quality": "The item is flimsy, broke, leaked, fell apart or wore out quickly",
   "skin reaction": "The product caused a rash, burning, itching, breakouts or another reaction on skin, scalp or eyes",
   "packaging or shipping damage": "The item arrived broken, opened, spilled or crushed because of packaging or delivery",
   "wrong item": "A different product, shade, size or quantity from what was ordered or pictured",
   "not worth the price": "The main complaint is value: too expensive or too little product for the price",
   "no complaint": "The review is positive or neutral and raises no problem"}',
         MAP('version', '2.1',
             'instructions', 'Choose exactly one label. If a review has more than one complaint, choose the one the reviewer stresses most.')
       ) AS ai_result
FROM workspace.week9.amazon_reviews
WHERE review_id <= 50;

-- Version 2.1 returns a VARIANT. Pull out the label and any error.
SELECT a.review_id,
       r.rating,
       variant_get(a.ai_result, '$.response[0].value', 'string') AS ai_label,
       variant_get(a.ai_result, '$.error_message', 'string')     AS error_message
FROM workspace.week9.ai_labels_sample a
JOIN workspace.week9.amazon_reviews r ON a.review_id = r.review_id
ORDER BY a.review_id;

-- ---------------------------------------------------------------------
-- All 2,000, in batches of 500. Each run classifies only reviews not done yet.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS workspace.week9.ai_labels_all (review_id BIGINT, ai_result VARIANT);

INSERT INTO workspace.week9.ai_labels_all
SELECT review_id,
       ai_classify(
         review_text,
         '{"did not work as described": "The product did not do what it claims, such as no effect, did not hold or did not last, without being broken",
   "poor quality": "The item is flimsy, broke, leaked, fell apart or wore out quickly",
   "skin reaction": "The product caused a rash, burning, itching, breakouts or another reaction on skin, scalp or eyes",
   "packaging or shipping damage": "The item arrived broken, opened, spilled or crushed because of packaging or delivery",
   "wrong item": "A different product, shade, size or quantity from what was ordered or pictured",
   "not worth the price": "The main complaint is value: too expensive or too little product for the price",
   "no complaint": "The review is positive or neutral and raises no problem"}',
         MAP('version', '2.1',
             'instructions', 'Choose exactly one label. If a review has more than one complaint, choose the one the reviewer stresses most.')
       )
FROM workspace.week9.amazon_reviews
WHERE review_id NOT IN (SELECT review_id FROM workspace.week9.ai_labels_all)
ORDER BY review_id
LIMIT 500;

SELECT COUNT(*) AS classified FROM workspace.week9.ai_labels_all;
-- Result: 500, then 1,000, 1,500 and 2,000 as you rerun the INSERT. A fifth run inserts 0 rows.

SELECT variant_get(ai_result, '$.response[0].value', 'string') AS ai_label,
       COUNT(*) AS reviews
FROM workspace.week9.ai_labels_all
GROUP BY ALL
ORDER BY reviews DESC;

-- Errors, if any
SELECT COUNT(*) AS reviews_with_errors
FROM workspace.week9.ai_labels_all
WHERE variant_get(ai_result, '$.error_message', 'string') IS NOT NULL;

-- Record for Homework 9 task 3: this exact call, the label list, the instructions, the
-- version (2.1) and the date you ran it.
-- The evaluation (confusion matrix, precision and recall against your 50 hand labels) is
-- yours to write: see the Week 9 evaluation video.
