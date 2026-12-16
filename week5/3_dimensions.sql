-- ETM 538, Week 5 video: Dimensions: the date dimension, role-playing dates, degenerate and junk dimensions
--
-- The queries from the video, in the order they appear. Run week5/dim_date.sql first.
-- These queries use full three-part names, so they run whatever your default schema is.
-- Run one query at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- The "Result" comments show what the initial load returns.

-- ---------------------------------------------------------------------
-- Creating dim_date: check it
-- ---------------------------------------------------------------------

SELECT *
FROM workspace.week5.dim_date
WHERE date_day = DATE'2017-11-24';
-- Result: date_key 20171124; 2017; quarter 4; month 11; November; 2017-11; day 6; Friday; is_weekend false.


-- ---------------------------------------------------------------------
-- One date dimension, several roles
-- ---------------------------------------------------------------------

-- dim_date plays two roles: pd is the purchase date, dd is the delivery date.
SELECT pd.is_weekend AS purchased_on_weekend,
       dd.is_weekend AS delivered_on_weekend,
       COUNT(*)      AS orders
FROM workspace.olist_bronze.orders o
JOIN workspace.week5.dim_date pd
  ON CAST(o.order_purchase_timestamp AS DATE) = pd.date_day
JOIN workspace.week5.dim_date dd
  ON CAST(o.order_delivered_customer_date AS DATE) = dd.date_day
WHERE o.order_status = 'delivered'
GROUP BY ALL
ORDER BY 1, 2;
-- Result: weekday/weekday 41,083; weekday/weekend 2,971; weekend/weekday 12,231; weekend/weekend 1,032.


-- ---------------------------------------------------------------------
-- Junk dimensions
-- ---------------------------------------------------------------------

SELECT payment_type,
       CASE WHEN payment_installments > 1 THEN 'several installments'
            ELSE 'one payment' END AS installment_plan,
       COUNT(*) AS payments
FROM workspace.olist_bronze.order_payments
GROUP BY ALL
ORDER BY 1, 2;
-- Result: five combinations. boleto, one payment, 12,414; credit_card, one payment, 14,394;
-- credit_card, several installments, 31,205; debit_card, one payment, 602; voucher, one payment, 3,771.
