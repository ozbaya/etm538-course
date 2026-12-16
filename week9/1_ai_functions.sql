-- ETM 538, Week 9 video: AI functions, demonstrated
--
-- Every row in these queries is a call to a language model, so every query is limited to a
-- few rows. Model output differs from run to run: there are no "Result" numbers to match.
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).

-- ---------------------------------------------------------------------
-- ai_translate: the first ten reviews with a comment
-- ---------------------------------------------------------------------
SELECT review_id,
       review_comment_message,
       ai_translate(review_comment_message, 'en') AS in_english
FROM workspace.olist_bronze.order_reviews
WHERE review_comment_message IS NOT NULL
ORDER BY review_id
LIMIT 10;

-- ---------------------------------------------------------------------
-- ai_analyze_sentiment, on the English translation
-- ---------------------------------------------------------------------
SELECT review_id,
       review_score,
       ai_translate(review_comment_message, 'en') AS in_english,
       ai_analyze_sentiment(ai_translate(review_comment_message, 'en')) AS sentiment
FROM workspace.olist_bronze.order_reviews
WHERE review_comment_message IS NOT NULL
ORDER BY review_id
LIMIT 10;

-- ---------------------------------------------------------------------
-- Does sentiment agree with the star rating? 20 one-star and 20 five-star reviews
-- ---------------------------------------------------------------------
WITH sample AS (
  (SELECT review_id, review_score, review_comment_message
   FROM workspace.olist_bronze.order_reviews
   WHERE review_score = 1 AND review_comment_message IS NOT NULL
   ORDER BY review_id LIMIT 20)
  UNION ALL
  (SELECT review_id, review_score, review_comment_message
   FROM workspace.olist_bronze.order_reviews
   WHERE review_score = 5 AND review_comment_message IS NOT NULL
   ORDER BY review_id LIMIT 20)
)
SELECT review_score,
       ai_analyze_sentiment(ai_translate(review_comment_message, 'en')) AS sentiment,
       COUNT(*) AS reviews
FROM sample
GROUP BY ALL
ORDER BY review_score, sentiment;

-- ---------------------------------------------------------------------
-- ai_classify with labels and definitions, version pinned
-- ---------------------------------------------------------------------
SELECT review_id,
       review_score,
       ai_translate(review_comment_message, 'en') AS in_english,
       variant_get(ai_classify(
         review_comment_message,
         '{"late or missing delivery": "The order arrived late, only partly or not at all",
           "product problem": "The product was damaged, defective, wrong or not as described",
           "seller or support problem": "The complaint is about the seller or customer service",
           "no complaint": "The review is positive or neutral and raises no problem"}',
         MAP('version', '2.1')
       ), '$.response[0].value', 'string') AS topic
FROM workspace.olist_bronze.order_reviews
WHERE review_score <= 2 AND review_comment_message IS NOT NULL
ORDER BY review_id
LIMIT 10;
