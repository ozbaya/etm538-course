-- ETM 538, Week 5 video: SCD types 0 to 3; Type 2 history from observed ZIP codes
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.
--
-- These queries show the logic on two people. Homework 5 builds the full dimension:
-- every customer, a surrogate key, a current flag, comments and validation.

-- ---------------------------------------------------------------------
-- Olist has no address history: one person's orders
-- ---------------------------------------------------------------------

SELECT o.order_purchase_timestamp, o.order_id,
       c.customer_zip_code_prefix, c.customer_city, c.customer_state
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_unique_id = 'f34cd7fd85a1f8baff886edf09567be3'
ORDER BY o.order_purchase_timestamp, o.order_id;
-- Result: four orders. Three on 2017-08-22 to ZIP prefix 89120 (timbo, SC); one on 2017-09-23 to 89107 (pomerode, SC).


-- ---------------------------------------------------------------------
-- Step 1: each order's ZIP and the one before it
-- ---------------------------------------------------------------------

WITH person_orders AS (
  SELECT c.customer_unique_id, o.order_id, o.order_purchase_timestamp,
         c.customer_zip_code_prefix AS observed_zip_prefix,
         c.customer_city            AS observed_city
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  WHERE c.customer_unique_id = 'f34cd7fd85a1f8baff886edf09567be3'
)
SELECT order_purchase_timestamp, order_id, observed_zip_prefix,
       LAG(observed_zip_prefix) OVER (PARTITION BY customer_unique_id
                                      ORDER BY order_purchase_timestamp, order_id) AS previous_zip_prefix
FROM person_orders
ORDER BY order_purchase_timestamp, order_id;
-- Result: previous_zip_prefix is empty, 89120, 89120, 89120.


-- ---------------------------------------------------------------------
-- Steps 2 and 3: keep the changes, then end each version when the next one starts
-- ---------------------------------------------------------------------

WITH person_orders AS (
  SELECT c.customer_unique_id, o.order_id, o.order_purchase_timestamp,
         c.customer_zip_code_prefix AS observed_zip_prefix,
         c.customer_city            AS observed_city
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  WHERE c.customer_unique_id IN ('f34cd7fd85a1f8baff886edf09567be3',
                                 '47c1a3033b8b77b3ab6e109eb4d5fdf3')
),
with_previous AS (
  SELECT *,
         LAG(observed_zip_prefix) OVER (PARTITION BY customer_unique_id
                                        ORDER BY order_purchase_timestamp, order_id) AS previous_zip_prefix
  FROM person_orders
),
changes AS (
  SELECT *
  FROM with_previous
  WHERE previous_zip_prefix IS NULL
     OR previous_zip_prefix <> observed_zip_prefix
)
SELECT customer_unique_id, observed_zip_prefix, observed_city,
       order_purchase_timestamp AS valid_from,
       LEAD(order_purchase_timestamp) OVER (PARTITION BY customer_unique_id
                                            ORDER BY order_purchase_timestamp, order_id) AS valid_to
FROM changes
ORDER BY customer_unique_id, valid_from;
-- Result: five versions.
-- 47c1a303...: 06634 jandira from 2017-08-07 14:14:22 to 2017-08-22 10:14:07;
--              06624 jandira from 2017-08-22 10:14:07 to 2017-09-27 17:59:26;
--              06634 jandira from 2017-09-27 17:59:26, current (valid_to empty).
-- f34cd7fd...: 89120 timbo from 2017-08-22 12:49:28 to 2017-09-23 19:56:00;
--              89107 pomerode from 2017-09-23 19:56:00, current.
