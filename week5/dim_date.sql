-- ETM 538, Week 5 starter file: dim_date
--
-- One row per calendar day, from 2016-01-01 to 2019-12-31. Olist orders run from 2016 to 2018;
-- the range adds margin for estimated delivery dates. Run this whole file once (click Run).
-- It creates the schema workspace.week5, where you also build your Homework 5 tables.
-- If your catalog isn't called workspace, change workspace to your catalog's name first.

CREATE SCHEMA IF NOT EXISTS workspace.week5;

CREATE OR REPLACE TABLE workspace.week5.dim_date AS
WITH days AS (
  SELECT explode(sequence(DATE'2016-01-01', DATE'2019-12-31', INTERVAL 1 DAY)) AS date_day
)
SELECT CAST(YEAR(date_day) * 10000 + MONTH(date_day) * 100 + DAY(date_day) AS INT) AS date_key,
       date_day,
       YEAR(date_day)                   AS calendar_year,
       QUARTER(date_day)                AS calendar_quarter,
       MONTH(date_day)                  AS month_number,
       DATE_FORMAT(date_day, 'MMMM')    AS month_name,
       DATE_FORMAT(date_day, 'yyyy-MM') AS year_month,
       DAYOFWEEK(date_day)              AS day_of_week_number,
       DATE_FORMAT(date_day, 'EEEE')    AS day_name,
       DAYOFWEEK(date_day) IN (1, 7)    AS is_weekend
FROM days;

-- Check: 1,461 days, keys 20160101 to 20191231.
SELECT COUNT(*) AS days, MIN(date_key) AS first_key, MAX(date_key) AS last_key
FROM workspace.week5.dim_date;
