-- ETM 538, Week 6 video: Sources, staging and marts; ref(), lineage and persist_docs
--
-- Run in the SQL editor after building the demo model with dbt (week6/dbt_demo/daily_orders.sql).
-- Replace <yourname> with the schema name in your dbt Cloud credentials.
-- daily_orders is a demo for the video, not part of Homework 6.

SELECT COUNT(*) AS days
FROM workspace.dbt_<yourname>_gold.daily_orders;
-- Result: 527 (with Drop 1 loaded).

SELECT *
FROM workspace.dbt_<yourname>_gold.daily_orders
WHERE purchase_date_key = 20171124;
-- Result: 1,176 orders, 0 canceled.
