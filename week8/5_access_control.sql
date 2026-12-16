-- ETM 538, Week 8 video: Access control: grants, column masks and row filters
--
-- Run these in your own workspace after your gold models are built.
-- Replace dbt_yourname with your dbt schema everywhere (keep _gold and _silver), and
-- analyst@example.com with the user you're granting to.
-- Run one statement at a time: highlight it and press Cmd+Enter (Mac) or Ctrl+Enter (Windows).
-- A mask or row filter you add here applies to every query on the table, the benchmarks
-- included: remove them when you're done (last section).

-- ---------------------------------------------------------------------
-- What does everyone get by default?
-- ---------------------------------------------------------------------
SHOW GRANTS ON CATALOG workspace;
SHOW GRANTS ON SCHEMA workspace.olist_bronze;
SHOW GRANTS ON SCHEMA workspace.dbt_yourname_silver;

-- ---------------------------------------------------------------------
-- An analyst who reads the gold layer only
-- ---------------------------------------------------------------------
-- In a company, grant to a group instead of a person.
GRANT USE CATALOG ON CATALOG workspace TO `analyst@example.com`;
GRANT USE SCHEMA ON SCHEMA workspace.dbt_yourname_gold TO `analyst@example.com`;
-- One grant on the schema covers every table and view in it, including metric views and
-- tables built later.
GRANT SELECT ON SCHEMA workspace.dbt_yourname_gold TO `analyst@example.com`;

-- Signed in as the analyst:
-- SELECT COUNT(*) FROM workspace.dbt_yourname_gold.fct_order_items;   -- works
-- SELECT COUNT(*) FROM workspace.dbt_yourname_silver.stg_orders;      -- permission denied
-- SELECT COUNT(*) FROM workspace.olist_bronze.orders;                 -- permission denied

-- ---------------------------------------------------------------------
-- A column mask
-- ---------------------------------------------------------------------
-- First create a group named location_viewers (Settings > Identity and access > Groups)
-- and don't add yourself. If is_account_group_member fails, try is_member('location_viewers').
CREATE OR REPLACE FUNCTION workspace.dbt_yourname_gold.mask_location(value STRING)
  RETURN CASE WHEN is_account_group_member('location_viewers') THEN value ELSE '*****' END;

ALTER TABLE workspace.dbt_yourname_gold.dim_customer
  ALTER COLUMN observed_zip_code_prefix SET MASK workspace.dbt_yourname_gold.mask_location;

SELECT customer_unique_id, observed_zip_code_prefix, observed_city, observed_state
FROM workspace.dbt_yourname_gold.dim_customer
LIMIT 5;
-- Result: observed_zip_code_prefix shows ***** for anyone outside location_viewers.
-- Then run dbt build --select dim_customer and run the SELECT again: is the mask still there?

-- ---------------------------------------------------------------------
-- A row filter
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS customer_rows FROM workspace.dbt_yourname_gold.dim_customer;
-- Result: 96,352 after Drop 2 with the Week 5 observed-location design.

CREATE OR REPLACE FUNCTION workspace.dbt_yourname_gold.sp_only(state STRING)
  RETURN is_account_group_member('all_states_viewers') OR state = 'SP';

ALTER TABLE workspace.dbt_yourname_gold.dim_customer
  SET ROW FILTER workspace.dbt_yourname_gold.sp_only ON (observed_state);

SELECT COUNT(*) AS customer_rows FROM workspace.dbt_yourname_gold.dim_customer;
-- Result: 40,407 (São Paulo only) for anyone outside all_states_viewers.

-- ---------------------------------------------------------------------
-- Remove them when you're done
-- ---------------------------------------------------------------------
ALTER TABLE workspace.dbt_yourname_gold.dim_customer DROP ROW FILTER;
ALTER TABLE workspace.dbt_yourname_gold.dim_customer ALTER COLUMN observed_zip_code_prefix DROP MASK;
