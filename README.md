# ETM 538: course SQL files

ETM 538, Portland State University, Winter 2027.

This repository holds the SQL files you copy into Databricks during the course. You only read and copy them. You never need to change anything here.

## How to copy a file into Databricks

You don't need a GitHub account to use this repository.

1. Click a folder, then a file. GitHub shows the SQL with line numbers.
2. Click **Copy raw file**, the copy button at the top right of the file. That copies the whole file.
3. In Databricks, open the SQL editor, create a new query and paste.

For the golden questions file, you copy one question and one SQL answer at a time, so select the text you need with your mouse instead.

## What's here

| Folder | File | When you use it |
|---|---|---|
| `week1` | `01_create_landing.sql` | Before Session 1: creates the `olist_bronze` schema and the `landing` volume |
| `week1` | `02_load_bronze.sql` | Before Session 1, and again in Weeks 6 and 7: loads the data files into the bronze tables |
| `week1` | `03_check_load.sql` | Before Session 1: checks the row counts after the load |
| `week1` | `ETM_538_Golden_Questions.sql` | Homework 1: the 20 benchmark questions and their SQL answers |
| `week2` | `1_olist_schema_follow_one_order.sql` to `5_sql_editor_lab.sql` | The queries from each Week 2 video, so you can run along |
| `week3` | `1_aggregates_and_group_by.sql` to `5_ctes_and_subqueries.sql` | The queries from each Week 3 video |
| `week4` | `1_window_functions_ranking.sql` to `4_verifying_ai_sql.sql`, and `5_olist_raw_examples_lab.sql` | The queries from each Week 4 video, and the lab's demo instructions and example SQL |
| `week5` | `dim_date.sql` | Week 5 (video 3) and Homework 5: creates the `workspace.week5` schema and the date dimension |
| `week5` | `1_why_dimensional_modeling.sql` to `6_modeling_for_llms.sql` | The queries from the Week 5 videos (video 5 has none) |
| `week6` | `2_loading_files.sql`, `4_sources_staging_marts.sql`, `6_lakeflow_pipeline_demo.sql`, `7_orchestration_and_cost.sql` | The queries from the Week 6 videos; the load itself is `week1/02_load_bronze.sql` |
| `week6/dbt_demo` | `daily_orders.sql`, `_marts.yml`, `_sources_reviews_test.yml` | The demo dbt model and YAML from videos 4 and 5. Not part of Homework 6 |
| `week7` | `1_metric_ambiguity.sql`, `3_metric_views.sql`, `4_olist_modeled_examples.sql`, `5_bad_batch_time_travel.sql` | The queries from the Week 7 videos, including the `mv_sales` metric view (video 2 has none) |
| `week7/dbt_demo` | `_marts.yml` | The Week 6 demo model's YAML with a model contract added, from video 5. Not part of any homework |
| `week8` | `4_error_categories.sql`, `5_access_control.sql`, `6_where_agents_break.sql` | The queries from the Week 8 videos (videos 1 to 3 have none). `5_access_control.sql` needs your own gold schema and leaves a mask and a row filter you should remove when done |
| `week9` | `1_ai_functions.sql`, `2_ai_mask.sql`, `4_classify_amazon_sample.sql` (Homework 9 starter: load, labels with definitions, hand-label table, sample, batches of 500), `6_reverse_etl_list.sql` | The queries from the Week 9 videos (videos 3 and 5 have none) |

## Slides

Each folder holds the files you use while watching that week's videos. Each video's slides are a Markdown file next to that week's SQL files. On GitHub they read as one page, with a line between slides. They're written for [Marp](https://marp.app), so they can also be shown as a slide deck (for example with the Marp extension for VS Code) or exported to PDF.

| Folder | Slides |
|---|---|
| `week1` | Setup, before Session 1: `V0.1_welcome_slides.md`, `V0.2_databricks_account_and_course_files_slides.md`, `V0.3_loading_the_course_data_slides.md`. In Session 1: `S1_concepts_and_genie_demo_slides.md`, the slides shown in class. After Session 1: `V1.2_olist_raw_genie_and_checkpoint_1_slides.md` |
| `week2` | `V2.1_olist_schema_slides.md` to `V2.5_sql_editor_lab_slides.md` |
| `week3` | `V3.1_aggregates_and_group_by_slides.md` to `V3.5_ctes_and_subqueries_slides.md` |
| `week4` | `V4.1_window_functions_ranking_slides.md` to `V4.5_olist_raw_examples_checkpoint_2_slides.md` |
| `week5` | `V5.1_why_dimensional_modeling_slides.md` to `V5.6_modeling_for_llms_slides.md` |
| `week6` | `V6.1_etl_elt_medallion_slides.md` to `V6.7_orchestration_and_cost_slides.md` |
| `week7` | `V7.1_metric_ambiguity_slides.md` to `V7.5_bad_batch_and_team_repo_slides.md` |
| `week8` | `V8.1_ai_agents_and_mcp_slides.md` to `V8.6_where_agents_break_slides.md` |
| `week9` | `V9.1_ai_functions_slides.md` to `V9.6_reverse_etl_slides.md` |
| `week10` | `V10.1_class_results_slides.md` (cells filled in from the class's results before recording) |

Most diagrams are written as text so they show in Marp. A few that show how tables relate (the Olist schema, joins, star schemas and the Week 8 error categories) are still Mermaid: GitHub draws them, and the Marp view shows them as code.

## Where the data is

The data files (Parquet) are on Canvas, in Files > Course data. They're not in this repository.

## One rule about the golden questions

The SQL answers in `week1/ETM_538_Golden_Questions.sql` exist only to score Genie. Don't use them, or close variants of them, as example SQL or instructions in any Genie space.

## Data credit

The course uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), licensed CC BY-NC-SA 4.0, and a sample of [Amazon Reviews'23](https://amazon-reviews-2023.github.io) from the McAuley Lab at UC San Diego.
