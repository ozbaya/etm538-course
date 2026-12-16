-- ETM 538, Week 6 demo video (V6.6): the same bronze-to-silver step as a Lakeflow pipeline.
-- Optional to try yourself. Follow the setup steps below.
--
--
-- Setup:
--   1. In the SQL editor, run: CREATE SCHEMA IF NOT EXISTS workspace.olist_pipeline;
--   2. New > ETL Pipeline. Click the catalog and schema next to the pipeline name
--      and set them to workspace and olist_pipeline.
--   3. Replace the sample code in the SQL file in the transformations folder with
--      everything below, then click Run pipeline.
-- The table names below have no catalog or schema, so they land in
-- workspace.olist_pipeline.

-- Bronze: a streaming table reads each file in the landing volume once, which is
-- the job COPY INTO does in the course's main pipeline. Run the pipeline again
-- after a new drop arrives and only the new file is read.
-- The TBLPROPERTIES line turns on TIMESTAMP_NTZ support, as in 02_load_bronze.sql.
-- If the pipeline rejects it, delete the line and run again.
CREATE OR REFRESH STREAMING TABLE orders_bronze
  COMMENT 'Raw Olist orders, loaded incrementally from the landing volume.'
  TBLPROPERTIES ('delta.feature.timestampNtz' = 'supported')
AS SELECT *
FROM STREAM read_files(
  '/Volumes/workspace/olist_bronze/landing/*/orders.parquet',
  format => 'parquet'
);

-- Silver: cleaned orders with data quality rules (expectations), the pipeline's
-- version of dbt tests. The two rules show two of the three actions:
--   known_status warns: rows that break it are kept and counted. dbt's
--     accepted_values test fails the build instead.
--   order_id_present drops rows that break it.
--   ON VIOLATION FAIL UPDATE (not used here) stops the whole update, like a
--     failing dbt test.
-- An expectation checks one row at a time, so catching duplicates (like the
-- repeated order item rows in Drop 2) takes an extra aggregate table. dbt has a
-- uniqueness test built in.
CREATE OR REFRESH STREAMING TABLE orders_silver (
  CONSTRAINT order_id_present EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT known_status EXPECT (order_status IN ('delivered', 'shipped', 'canceled', 'unavailable',
                                                   'invoiced', 'processing', 'created', 'approved'))
)
  COMMENT 'Olist orders with timestamps cast to TIMESTAMP and data quality rules applied.'
AS SELECT
  order_id,
  customer_id,
  order_status,
  CAST(order_purchase_timestamp AS TIMESTAMP) AS order_purchase_timestamp,
  CAST(order_delivered_customer_date AS TIMESTAMP) AS order_delivered_customer_date,
  CAST(order_estimated_delivery_date AS TIMESTAMP) AS order_estimated_delivery_date
FROM STREAM(orders_bronze);

-- Result after the initial load and Drop 1: orders_bronze and orders_silver have 80,450 rows each;
-- order_id_present drops 0 rows; known_status flags 0 rows. A second run adds 0 rows.
