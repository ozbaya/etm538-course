-- ETM 538, Week 9 video: Reverse ETL to Google Sheets with Hightouch
--
-- The model query for the demo list: the top 20 product categories by revenue in May 2018,
-- for a merchandising team. Revenue is item price; canceled and unavailable orders don't
-- count. Replace dbt_yourname with your dbt schema (keep _gold).

SELECT product_category,
       COUNT(DISTINCT order_id)                                        AS orders,
       ROUND(SUM(price), 2)                                            AS revenue,
       ROUND(SUM(price + freight_value) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM workspace.dbt_yourname_gold.fct_order_items
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND purchase_date_key BETWEEN 20180501 AND 20180531
GROUP BY product_category
ORDER BY revenue DESC
LIMIT 20;
-- Result: 20 rows. watches_gifts 596 orders, 123,872.66, 222.51; health_beauty 681,
-- 95,950.68, 161.38; bed_bath_table 605, 71,664.93, 140.71.
