-- First session, step 3: row counts for all nine bronze tables
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM workspace.olist_bronze.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM workspace.olist_bronze.order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM workspace.olist_bronze.order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM workspace.olist_bronze.order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM workspace.olist_bronze.customers
UNION ALL SELECT 'sellers', COUNT(*) FROM workspace.olist_bronze.sellers
UNION ALL SELECT 'products', COUNT(*) FROM workspace.olist_bronze.products
UNION ALL SELECT 'product_category_name_translation', COUNT(*) FROM workspace.olist_bronze.product_category_name_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM workspace.olist_bronze.geolocation
ORDER BY table_name;

-- Column types: timestamps should be TIMESTAMP or TIMESTAMP_NTZ, prices DOUBLE, IDs STRING
DESCRIBE TABLE workspace.olist_bronze.orders;
DESCRIBE TABLE workspace.olist_bronze.order_items;

-- Load history: one WRITE (COPY INTO) entry per load
DESCRIBE HISTORY workspace.olist_bronze.orders;
