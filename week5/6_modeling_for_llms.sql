-- ETM 538, Week 5 video: Modeling for LLMs: naming, comments in Unity Catalog and removing ambiguous columns
--
-- Comments on the starter dim_date. Run week5/dim_date.sql first.
-- Then open week5.dim_date in Catalog Explorer to see them.

COMMENT ON TABLE workspace.week5.dim_date IS
  'Calendar dimension: one row per day from 2016-01-01 to 2019-12-31. Join facts on date_key.';

ALTER TABLE workspace.week5.dim_date
  ALTER COLUMN date_key COMMENT 'Integer key in the form YYYYMMDD, for example 20171124. Fact tables store one date key per role, such as purchase_date_key.';

ALTER TABLE workspace.week5.dim_date
  ALTER COLUMN day_of_week_number COMMENT '1 = Sunday through 7 = Saturday.';

ALTER TABLE workspace.week5.dim_date
  ALTER COLUMN is_weekend COMMENT 'True for Saturday and Sunday.';

-- Check: the comments are stored in Unity Catalog.
DESCRIBE TABLE EXTENDED workspace.week5.dim_date;
