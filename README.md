# ETM 538: course SQL files

ETM 538, Portland State University, Winter 2027.

This repository holds the SQL files you copy into Databricks during the course. You only read and copy them. You never need to change anything here.

## Open the files in VS Code in your browser

1. Sign in to GitHub. (github.dev only works when you're signed in.)
2. On this page, click in the address bar and change `github.com` to `github.dev`, so the address reads `github.dev/ozbaya/etm538-course`. Press Enter. Pressing the `.` key on this page does the same thing.
3. Visual Studio Code opens in your browser, and the address changes to `vscode.dev/github/ozbaya/etm538-course`. That's normal. The first time, a box says the GitHub Repositories extension wants to sign in using GitHub: click **Allow**.
4. The files are in the Explorer on the left. Click a folder to open it, then click a file.
5. Click inside the file, press Cmd+A (Mac) or Ctrl+A (Windows) to select everything and copy it.
6. In Databricks, open the SQL editor, create a new query and paste.

If github.dev won't open, open the file here on github.com instead and use the copy button above the file's contents.

## What's here

| Folder | File | When you use it |
|---|---|---|
| `setup` | `01_create_landing.sql` | Session 1: creates the `olist_bronze` schema and the `landing` volume |
| `setup` | `02_load_bronze.sql` | Session 1, and again in Weeks 6 and 7: loads the data files into the bronze tables |
| `setup` | `03_check_load.sql` | Session 1: checks the row counts after the load |
| `week1` | `ETM_538_Golden_Questions.sql` | Homework 1: the 20 benchmark questions and their SQL answers |
| `week2` | `1_olist_schema_follow_one_order.sql` to `5_sql_editor_lab.sql` | The queries from each Week 2 video, so you can run along |

## Where the data is

The data files (Parquet) are on Canvas, in Files > Course data. They're not in this repository.

## One rule about the golden questions

The SQL answers in `week1/ETM_538_Golden_Questions.sql` exist only to score Genie. Don't use them, or close variants of them, as example SQL or instructions in any Genie space.

## Data credit

The course uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), licensed CC BY-NC-SA 4.0, and a sample of [Amazon Reviews'23](https://amazon-reviews-2023.github.io) from the McAuley Lab at UC San Diego.
