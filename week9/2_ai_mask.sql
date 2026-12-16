-- ETM 538, Week 9 video: Personal information first: ai_mask before text reaches a model
--
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).

-- How many reviews contain long digit strings? Count them; don't display them.
SELECT COUNT(*) AS reviews_with_long_numbers
FROM workspace.olist_bronze.order_reviews
WHERE review_comment_message RLIKE '[0-9]{4,5}[- ]?[0-9]{4}';
-- Result: 4 after Drop 2 (3 before it): three phone numbers and part of an order number.

-- ai_mask on a made-up review. Version 1.0 (the default) takes plain-word labels and
-- returns the text with [MASKED] in place of what it finds.
SELECT ai_mask(
         'Meu nome é João Silva, telefone (11) 98765-4321, email joao@example.com. O produto chegou quebrado.',
         array('person', 'phone', 'email')
       ) AS masked;

-- Mask first, then send the masked text to any other model.
WITH masked AS (
  SELECT review_id,
         ai_mask(review_comment_message, array('person', 'phone', 'email', 'address')) AS clean_text
  FROM workspace.olist_bronze.order_reviews
  WHERE review_score = 1 AND review_comment_message IS NOT NULL
  ORDER BY review_id
  LIMIT 10
)
SELECT review_id,
       clean_text,
       ai_analyze_sentiment(ai_translate(clean_text, 'en')) AS sentiment
FROM masked;
