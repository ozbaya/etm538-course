-- First session, step 2 (and every later load): load every file in the landing volume
-- that hasn't been loaded yet. Files sit in one folder per load:
--   /Volumes/workspace/olist_bronze/landing/initial/orders.parquet
--   /Volumes/workspace/olist_bronze/landing/drop1/orders.parquet  ...
-- COPY INTO remembers which files it has loaded, so rerunning this file is safe:
-- it loads only new files. Reference tables (sellers, products, translation,
-- geolocation) exist only in the initial folder.
--
-- Olist timestamps have no time zone, so they load as TIMESTAMP_NTZ. Delta needs
-- that feature turned on before the first load, which the ALTER TABLE lines do.
-- Keeping TIMESTAMP_NTZ means every workspace sees the same dates, whatever its
-- time zone setting, so the golden answers don't shift.

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.orders;
ALTER TABLE workspace.olist_bronze.orders SET TBLPROPERTIES ('delta.feature.timestampNtz' = 'supported');
COPY INTO workspace.olist_bronze.orders
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/orders.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.order_items;
ALTER TABLE workspace.olist_bronze.order_items SET TBLPROPERTIES ('delta.feature.timestampNtz' = 'supported');
COPY INTO workspace.olist_bronze.order_items
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/order_items.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.order_payments;
COPY INTO workspace.olist_bronze.order_payments
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/order_payments.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.order_reviews;
ALTER TABLE workspace.olist_bronze.order_reviews SET TBLPROPERTIES ('delta.feature.timestampNtz' = 'supported');
COPY INTO workspace.olist_bronze.order_reviews
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/order_reviews.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.customers;
COPY INTO workspace.olist_bronze.customers
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/customers.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.sellers;
COPY INTO workspace.olist_bronze.sellers
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/sellers.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.products;
COPY INTO workspace.olist_bronze.products
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/products.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.product_category_name_translation;
COPY INTO workspace.olist_bronze.product_category_name_translation
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/product_category_name_translation.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');

CREATE TABLE IF NOT EXISTS workspace.olist_bronze.geolocation;
COPY INTO workspace.olist_bronze.geolocation
  FROM '/Volumes/workspace/olist_bronze/landing/'
  FILEFORMAT = PARQUET
  PATTERN = '*/geolocation.parquet'
  FORMAT_OPTIONS ('mergeSchema' = 'true')
  COPY_OPTIONS ('mergeSchema' = 'true');
