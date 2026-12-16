-- ETM 538, Week 4 video: Dates, timestamps and time-based questions
--
-- The queries from the video, in the order they appear. First set the SQL editor's
-- catalog and schema dropdowns to workspace and olist_bronze (the Week 2 lab video shows how).
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Pulling out parts: year, weekday, hour
-- ---------------------------------------------------------------------
SELECT DAYOFWEEK(order_purchase_timestamp)        AS day_number,
       DATE_FORMAT(order_purchase_timestamp, 'E') AS weekday,
       COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-01-01'
GROUP BY ALL
ORDER BY day_number;
-- Result: Sun 5,486; Mon 7,188; Tue 7,170; Wed 6,775; Thu 6,516; Fri 6,915; Sat 5,051.


-- ---------------------------------------------------------------------
-- Ranges: why BETWEEN loses a day
-- ---------------------------------------------------------------------
-- Wrong on a timestamp column:
SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp BETWEEN '2017-11-01' AND '2017-11-30';
-- Result: 7,277. Wrong: the 267 orders placed on November 30 are missing.

-- Right: greater than or equal to the first day, strictly less than the day after the last.
SELECT COUNT(*) AS orders
FROM orders
WHERE order_purchase_timestamp >= '2017-11-01'
  AND order_purchase_timestamp <  '2017-12-01';
-- Result: 7,544


-- ---------------------------------------------------------------------
-- Days between two dates
-- ---------------------------------------------------------------------
-- Promised delivery time. DATEDIFF takes the later date first.
SELECT YEAR(order_purchase_timestamp) AS purchase_year,
       ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) AS promised_days
FROM orders
GROUP BY ALL
ORDER BY purchase_year;
-- Result: 2016: 55.5; 2017: 25.4; 2018: 26.1.


-- ---------------------------------------------------------------------
-- "Late": comparing a timestamp with a date
-- ---------------------------------------------------------------------
SELECT order_id, order_delivered_customer_date, order_estimated_delivery_date
FROM orders
WHERE order_id = '8563039e855156e48fccee4d611a3196';
-- Result: delivered 2018-03-20 00:59:25; estimated 2018-03-20 00:00:00.

SELECT COUNT(*) AS delivered_orders,
       COUNT_IF(order_delivered_customer_date > order_estimated_delivery_date) AS late_by_timestamp,
       COUNT_IF(CAST(order_delivered_customer_date AS DATE)
                > CAST(order_estimated_delivery_date AS DATE))               AS late_by_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
-- Result: 57,317 delivered orders; 4,394 late by timestamp; 3,785 late by date.
-- 609 deliveries arrived on the promised day but are "late" by timestamp.
