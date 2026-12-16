-- First session, step 1: create the bronze schema and the landing volume.
-- Free Edition's default catalog is usually named `workspace`. If yours has
-- another name, replace `workspace` in every file.
CREATE SCHEMA IF NOT EXISTS workspace.olist_bronze;
CREATE VOLUME IF NOT EXISTS workspace.olist_bronze.landing;
