-- ETM 538, Week 6 video: Loading files: volumes and COPY INTO
--
-- The load itself is week1/02_load_bronze.sql and the check is week1/03_check_load.sql,
-- the same files you ran before Session 1. Run the load file again after each new drop.
-- The "Result" comments show what you should see after Drop 1 (March to May 2018).

-- After uploading the five Drop 1 files to landing/drop1 and running 02_load_bronze.sql:
-- Result: orders 21,023 rows inserted; order_items 24,117; order_payments 21,856;
-- order_reviews 20,929; customers 21,023; sellers, products, translation and geolocation 0.

-- After running 03_check_load.sql:
-- Result: orders 80,450; order_items 91,231; order_payments 84,242; order_reviews 80,302;
-- customers 80,450; the other tables unchanged.

DESCRIBE HISTORY workspace.olist_bronze.orders;
-- Result: one row per change to the table, newest first, including two COPY INTO operations.
