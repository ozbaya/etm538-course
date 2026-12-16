---
marp: true
theme: default
paginate: true
style: |
  section.dense { font-size: 26px; }
  section.dense table { font-size: 24px; }
  section.dense pre { font-size: 20px; }
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Why data platforms exist in the AI era

ETM 538, Session 1

---

<!-- _class: lead -->

# Part 1: Decision support

Why data warehouses exist

---

## Two kinds of questions

| Operational | Analytical |
|---|---|
| Where is order 4,217 right now? | Which states wait longest for deliveries? |
| Has this customer paid? | Did Black Friday bring new customers or old ones? |
| Is this product in stock? | Which sellers drive our bad reviews? |
| **One record, right now** | **Many records, over time** |

Running the business vs. **deciding how to run it**.

---

## Why not ask the operational system?

- **It's busy.** A big analytical query slows down checkout
- **It forgets.** An order's status is overwritten as it moves; last month's state is gone
- **It's scattered.** Orders, payments, reviews and shipping live in different systems
- **It disagrees with itself.** Each system has its own "customer" and its own "revenue"

So companies copy the data into a separate store **built for questions**.

---

## What a decision support system must do

Kimball's list (Ch. 1), in short:

- Make information **easy to find and understand**
- Present it **consistently**: one definition, one number
- **Adapt** to change without breaking what works
- Deliver it **in time** to act on
- **Protect** it
- Be the **trusted foundation** for decisions, which only happens if the business **accepts** it

---

<!-- _class: lead -->

## Discussion

Where does your organization keep "the numbers"?

Who argues about them?

---

<!-- _class: lead -->

# Part 2: OLTP vs. OLAP

Using Olist

---

## Olist, the term's data

- A Brazilian marketplace connecting small sellers to customers
- **Nine raw tables**: orders, items, payments, reviews, customers, sellers, products, category names, geolocation
- Today's load: **59,427 orders**, September 2016 to February 2018
- Two more batches arrive in Weeks 6 and 7, like a real feed

---

## Olist's order system: OLTP

```mermaid
flowchart LR
    C["customer checks out"] --> O["1 order row"]
    O --> I["1 to 21 item rows"]
    O --> P["1 or more payment rows"]
    O -. "weeks later" .-> R["a review row"]
```

**Online transaction processing:** many small writes, each touching a few rows, thousands of times a day. Built to record **one order correctly and fast**.

---

<!-- _class: dense -->
## OLTP vs. OLAP

| | OLTP: the order system | OLAP: the warehouse |
|---|---|---|
| Purpose | run the business | understand it |
| Users | customers, staff, applications | analysts, managers, **AI tools** |
| Typical query | one order, by its ID | all orders, grouped by month and state |
| Rows per query | a few | thousands to billions |
| Design | normalized: no repeated data | dimensional: easy to read and sum |
| History | current state, overwritten | every change, kept |
| Freshness | this second | minutes to a day behind |

---

## The path data takes

```mermaid
flowchart LR
    A["order system"] --> L["load"]
    B["payments"] --> L
    C["reviews"] --> L
    L --> W[("warehouse:<br/>raw, cleaned, modeled")]
    W --> D["dashboards"]
    W --> AN["analysts"]
    W --> AI["AI tools"]
```

This term you build the middle: **load, clean, model, define, govern**.

---

<!-- _class: lead -->

# Part 3: Architecture trade-offs

and today's platforms

---

## Warehouse vs. lakehouse

| Warehouse | Lakehouse |
|---|---|
| structured tables in the platform's own storage | open table files in cheap cloud storage |
| SQL first | SQL, plus Python and machine learning on the same files |
| the classic design (Kimball, 1990s on) | newer (Databricks, about 2020) |

The line is blurring: warehouses read open files, lakehouses behave like warehouses. **The modeling ideas are the same.**

---

## ETL vs. ELT

| ETL | ELT |
|---|---|
| **transform before** loading | **load raw first**, transform inside the platform |
| a separate tool does the work | SQL in the warehouse does the work |
| raw data often not kept | raw data kept: you can rebuild |

Most modern stacks are ELT. This course: raw files → bronze → **dbt** builds silver and gold.

---

## Batch vs. streaming; tables vs. views

**Batch:** load every hour or day. Simple, cheap, a little behind.
**Streaming:** process each event as it arrives. Fresh, more moving parts.

**Table:** stored results. Fast to read, must be rebuilt.
**View:** a saved query. Always current, recomputed on every read.

Each choice trades **freshness, cost and simplicity**. There's no universal answer, only the right one for a question.

---

<!-- _class: dense -->
## The platforms you'll meet

| Platform | In one line |
|---|---|
| **Databricks** | lakehouse on open tables, with Unity Catalog governance and Genie (**this course**) |
| **Snowflake** | cloud data warehouse with storage and compute separated |
| **BigQuery** | Google's serverless warehouse |
| **Redshift** | Amazon's warehouse |
| **Microsoft Fabric** | Microsoft's analytics platform on one shared lake |
| **DuckDB** | an analytical database that runs on your laptop |

Learn the **concepts** once; each platform is a syntax lookup.

---

<!-- _class: lead -->

# Part 4: AI as a consumer

---

## A new kind of user

- People ask questions **in words**; an AI writes the SQL
- In Databricks: **Genie**. Elsewhere: Snowflake Cortex Analyst, agents through MCP
- The AI reads the same tables people do, **without knowing what anyone meant by them**

If "revenue" has three definitions in your company, the AI will find all three.

---

## Spider 2.0: how hard is real-world SQL?

- A research benchmark: **632** text-to-SQL problems from real enterprise databases, often with **over 1,000 columns**
- At publication (2024), the best agent solved **21.3%**
- The same kind of system scored **91.2%** on the older Spider 1.0 and **73.0%** on BIRD

Clean classroom schemas are easy. **Real schemas, dialects and business definitions are hard.** The leaderboard has moved since: spider2-sql.github.io

---

## The course's bet

Raw tables make AI guess. **Modeled tables, documented columns and defined metrics** should make it guess less.

We'll measure it, all term:

| Checkpoint | Week | Genie spaces, run the same day |
|---|---|---|
| 1 | 1 | Olist Raw |
| 2 | 4 | Olist Raw, Olist Raw + Examples |
| 3 | 8 | Olist Raw, Olist Raw + Examples, Olist Modeled |

---

<!-- _class: lead -->

## Discussion

If AI can write SQL, why would a company still pay for a data platform and a data team?

---

<!-- _class: lead -->

# Part 5: Genie on raw data

A demo and an exercise

---

## The demo: Olist Raw

1. Genie > **New** > name it **Olist Raw**
2. Add the **nine raw tables** from `workspace.olist_bronze`
3. No descriptions, no instructions, no examples: **the control**
4. Ask it questions from the course's benchmark set

You build the same space in Homework 1.

---

<!-- _class: dense -->
## Questions to ask it live

| ID | Type | Question |
|---|---|---|
| IQ01 | Simple lookup | How many orders placed in 2017 have the status "delivered"? |
| IQ06 | Joins and aggregation | What were the top 5 product categories by item revenue (excluding freight) for orders placed in 2017, excluding canceled and unavailable orders? Show category names in English. |
| IQ11 | Metric ambiguity | What was the average order value in January 2018? |

For each one: **the answer, then the SQL Genie wrote.**

---

## Reference checkpoint 1 (my run)

| Question type | Questions | Answer right |
|---|---|---|
| Simple lookups | 5 | *(fill in)* |
| Joins and aggregation | 5 | *(fill in)* |
| Metric ambiguity | 5 | *(fill in)* |
| Time and window logic | 5 | *(fill in)* |
| **All 20** | **20** | *(fill in)* |

Run on *(fill in date)*, Chat mode, on the raw tables only.

---

## Exercise: same question, two answers

Question: *(fill in from the reference runs)*

| | Answer A | Answer B |
|---|---|---|
| Result | *(fill in)* | *(fill in)* |

**Vote:** which one is right? Why?

---

<!-- _class: dense -->
## Two queries a model could write

"How many customers placed an order in the first half of 2017?"

```sql
-- A
SELECT COUNT(DISTINCT c.customer_id) ...
-- B
SELECT COUNT(DISTINCT c.customer_unique_id) ...
-- both: orders from Jan 1 to Jun 30, 2017, not canceled or unavailable
```

| | Counts | Result |
|---|---|---|
| A | `customer_id` | **14,344** |
| B | `customer_unique_id` | **13,983** |

Both run. Both look plausible. In Olist, `customer_id` is created **for every order**; the person is `customer_unique_id`.

---

## What tracing the SQL shows

- The two answers differ in **one column** or **one filter**, not in effort
- Nothing in the raw tables says which column means "customer"
- A person who knows the business knows; **the model has to guess**

Weeks 2 to 4: you learn to read the SQL.
Weeks 5 to 7: you build the context that makes the guess unnecessary.
