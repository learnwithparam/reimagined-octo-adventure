# SQL Masterclass: Zero to Data Scientist

![AI Bootcamp Open Graph preview](https://www.learnwithparam.com/ai-bootcamp/opengraph-image)

Welcome to the **SQL Masterclass**! This workshop is designed to take you from writing your first `SELECT` statement to authoring advanced data analytics pipelines with Window Functions, CTEs, and PostgreSQL-specific optimizations.

> Regional pricing is available for eligible learners, with discounts of up to 60% in supported regions. Start here: https://www.learnwithparam.com/ai-bootcamp

## 📊 The Dataset (Olist E-Commerce)

This course uses a real-world e-commerce dataset containing over 100,000 orders from Olist, a Brazilian marketplace. 

You will be querying real customers, real products, and real transactions across 9 tables.

```text
┌──────────────────────┐         ┌──────────────────────┐
│       CUSTOMERS      │         │        SELLERS       │
│ customer_id (PK)     │         │ seller_id (PK)       │
│ zip_code, city, state│         │ zip_code, city, state│
└──────────┬───────────┘         └──────────┬───────────┘
           │                                │
           │ 1                            1 │
           │                                │
           │ *                            * │
┌──────────▼───────────┐         ┌──────────▼───────────┐
│        ORDERS        │ 1     * │      ORDER ITEMS     │
│ order_id (PK)        ├─────────► order_id (FK)        │
│ customer_id (FK)     │         │ product_id (FK)      │
│ status, timestamps   │         │ seller_id (FK)       │
└──────────┬───────────┘         │ price, freight_value │
           │                     └──────────┬───────────┘
           │                                │                   
           │ *                            * │                   
┌──────────▼───────────┐         ┌──────────▼───────────┐
│    ORDER PAYMENTS    │         │       PRODUCTS       │
│ order_id (FK)        │         │ product_id (PK)      │
│ type, value, status  │         │ category, weight, cm │
└──────────────────────┘         └──────────────────────┘
```

---

## 🚀 Getting Started: Self-Study Setup

This masterclass offers two ways to set up the practice database:

### Option A: The Full Experience (PostgreSQL via Docker)
This is the recommended path. We use Docker to spin up a PostgreSQL 16 database specifically for this course, isolated on **port 5439** so it never conflicts with your other local projects.

**Prerequisites:** Docker, Docker Compose, Python 3.

```bash
# 1. Enter the directory
cd lwp-workshops/sql-masterclass

# 2. Prepare the environment (downloads data, sets up python dependencies)
make setup

# 3. Start the PostgreSQL database and Adminer UI (Background containers)
make up

# 4. Load the 100k+ rows of E-Commerce data into PostgreSQL
make init-db

# 5. Connect and start learning!
# We provide Adminer, a lightweight web-based database explorer.
# Go to: http://localhost:8080
# System: PostgreSQL | Server: postgres | Username: postgres | Password: masterclass | Database: ecommerce

# Or connect using any visual client (DBeaver, DataGrip) via:
# Host: localhost | Port: 5439 | User: postgres | Pass: masterclass | DB: ecommerce
# Or connect via CLI:
docker exec -it sql-masterclass-db psql -U postgres -d ecommerce
```

### Option B: The Quick Start (SQLite)
If you don't have Docker, you can use SQLite. Note that Chapters 13–15 require PostgreSQL specifically and will not run on SQLite.

```bash
# 1. Enter the directory
cd lwp-workshops/sql-masterclass

# 2. Make sure you ran `make setup` first to get the data
make setup

# 3. Initialize the SQLite database
make init-sqlite

# 4. Start practicing!
sqlite3 ecommerce.db
```

---

## 🧪 Testing Your Knowledge

We have included an automated test suite. As you complete exercises across the 15 chapters, simply run:

```bash
make verify
```

This will run every single Query your `.sql` files contain against your local database to proactively find syntax errors or table mismatches!

---

## 📚 The Curriculum

There are 15 `.sql` files in this directory. Each file contains explanations, heavily commented examples, exercises, and solutions. 
If you prefer reading Markdown, the `docs/` folder contains a beautifully formatted **Step-by-Step Lesson Guide** with `Mermaid` diagrams for every single chapter.

| Level | Chapter File | Topics Covered | Doc Guide |
|-------|--------------|----------------|-----------|
| 🟢 Beginner | `01-select-basics.sql` | `SELECT`, `LIMIT`, `AS` | [Doc](docs/01-select-basics.md) |
| 🟢 Beginner | `02-filtering-with-where.sql` | `=`, `>`, `<`, `AND`, `OR`, `IN()`, `BETWEEN` | [Doc](docs/02-filtering-with-where.md) |
| 🟢 Beginner | `03-sorting-and-distinct.sql` | `ORDER BY`, `ASC`, `DESC`, `DISTINCT` | [Doc](docs/03-sorting-and-distinct.md) |
| 🟢 Beginner | `04-aggregate-functions.sql` | `SUM()`, `COUNT()`, `AVG()`, `MIN()`, `MAX()` | [Doc](docs/04-aggregate-functions.md) |
| 🟢 Beginner | `05-group-by-and-having.sql` | `GROUP BY`, `HAVING` | [Doc](docs/05-group-by-and-having.md) |
| 🟡 Intermediate | `06-case-expressions.sql` | `CASE WHEN...`, Pivot | [Doc](docs/06-case-expressions.md) |
| 🟡 Intermediate | `07-joins.sql` | `INNER`, `LEFT`, `CROSS`, Self Joins | [Doc](docs/07-joins.md) |
| 🟡 Intermediate | `08-subqueries-and-ctes.sql` | Subqueries, `WITH` CTEs | [Doc](docs/08-subqueries-and-ctes.md) |
| 🟡 Intermediate | `09-set-operations.sql` | `UNION`, `INTERSECT`, `EXCEPT` | [Doc](docs/09-set-operations.md) |
| 🔴 Advanced | `10-date-and-string-functions.sql` | `EXTRACT()`, Date Math | [Doc](docs/10-date-and-string-functions.md) |
| 🔴 Advanced | `11-window-functions.sql` | `OVER()`, `ROW_NUMBER()`, `LAG()` | [Doc](docs/11-window-functions.md) |
| 🔴 Advanced | `12-advanced-analytics.sql` | Cohorts, RFM, Funnels, CLV | [Doc](docs/12-advanced-analytics.md) |
| 🟣 PostgreSQL | `13-postgresql-data-types.sql` | `::NUMERIC`, Arrays, `JSONB` | [Doc](docs/13-postgresql-data-types.md) |
| 🟣 PostgreSQL | `14-postgresql-functions.sql` | `DATE_TRUNC`, `FILTER` | [Doc](docs/14-postgresql-functions.md) |
| 🟣 PostgreSQL | `15-views-indexes-performance.sql`| `VIEW`, `INDEX`, `EXPLAIN` | [Doc](docs/15-views-indexes-performance.md) |
| 🟣 PostgreSQL | `16-schema-design-normalization.sql` | 3NF vs Star Schema; Building Fact/Dimension tables. | [Doc](docs/16-schema-design-normalization.md) |
| 🟣 PostgreSQL | `17-advanced-indexing.sql` | Composite, Partial (`WHERE`), and Expression indexes. | [Doc](docs/17-advanced-indexing.md) |
| 🟣 PostgreSQL | `18-table-partitioning.sql` | Declarative Date Partitioning for massive scalability. | [Doc](docs/18-table-partitioning.md) |
| 🟣 PostgreSQL | `19-transactions-and-locks.sql` | ACID, `BEGIN/COMMIT/ROLLBACK`, and Row-Level Locks. | [Doc](docs/19-transactions-and-locks.md) |
| 🟣 PostgreSQL | `20-stored-procedures-triggers.sql` | PL/pgSQL loops, custom functions, and Audit Triggers. | [Doc](docs/20-stored-procedures-triggers.md) |
