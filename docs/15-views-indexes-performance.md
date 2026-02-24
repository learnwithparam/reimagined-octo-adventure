# Chapter 15: Views, Indexes & Performance

This chapter transitions from data analysis to "Production Mastery." Understanding how to save queries, cache expensive results, and optimize query speed is what separates a beginner from a professional database engineer.

> [!WARNING]
> These features are specific to PostgreSQL and will not function in SQLite.

## 15.1 Views — Virtual Tables

A view is a saved query that acts like a table. It doesn't store data itself; instead, it runs the underlying query every time you access the view.

```sql
CREATE OR REPLACE VIEW v_order_details AS
SELECT
    o.order_id,
    c.customer_state,
    oi.price + oi.freight_value AS total_cost
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id;

-- Use it like a table
SELECT * FROM v_order_details WHERE customer_state = 'SP';
```

## 15.2 Materialized Views — Cached Data

A materialized view physically stores the query result. This makes it incredibly fast to query for reports but means it must be "refreshed" manually to see new data.

```sql
CREATE MATERIALIZED VIEW mv_monthly_revenue AS
SELECT DATE_TRUNC('month', order_purchase_timestamp::TIMESTAMP) AS month, SUM(price) AS revenue
FROM order_items oi JOIN orders o ON oi.order_id = o.order_id
GROUP BY 1;

-- To update with the latest data
REFRESH MATERIALIZED VIEW mv_monthly_revenue;
```

## 15.3 Indexes — The Speed Boost

Indexes are separate data structures (usually B-Trees) that allow the database to find rows without scanning the entire table.

- **B-Tree (Default):** Good for equality, ranges, and sorting.
- **Partial Index:** Only indexes rows that meet a specific condition.
- **Expression Index:** Indexes the result of a function.

```sql
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_orders_delivered ON orders(order_delivered_customer_date) WHERE order_status = 'delivered';
```

## 15.4 EXPLAIN — Reading Query Plans

`EXPLAIN ANALYZE` is your most important tool for debugging slow queries. It shows how the database intends to execute your query and how long each step takes.

```sql
EXPLAIN ANALYZE
SELECT COUNT(*) FROM orders WHERE order_status = 'delivered';
```

## 15.5 Performance Best Practices

1.  **Early Filtering:** Use `WHERE` clauses to reduce data volume before joining.
2.  **Avoid SELECT *:** Retrieve only the columns you actually need.
3.  **Indexes on Join Keys:** Ensure columns used in `ON` clauses are indexed.
4.  **Avoid Functions in WHERE:** Using a function on a column (e.g., `WHERE EXTRACT(...) = 2018`) prevents the use of standard indexes. Use range checks instead.

---

## Exercises

1.  Create a view called `v_product_performance` that shows each product category with its total items sold and total revenue.
2.  Create a materialized view of daily order counts. Then query it for the busiest day of the week.
3.  Run `EXPLAIN ANALYZE` on a complex JOIN and identify the "Sequential Scans" vs. "Index Scans."
4.  Create an index to speed up filters on `payment_type` in the `order_payments` table.

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
CREATE VIEW v_product_performance AS SELECT p.product_category_name AS cat, COUNT(*) AS n, SUM(oi.price) AS r FROM order_items oi JOIN products p ON oi.product_id = p.product_id GROUP BY 1;

-- Exercise 2
CREATE MATERIALIZED VIEW mv_daily AS SELECT order_purchase_timestamp::DATE AS d, COUNT(*) AS c FROM orders GROUP BY 1; SELECT EXTRACT(DOW FROM d) AS dow, AVG(c) FROM mv_daily GROUP BY 1 ORDER BY 2 DESC;

-- Exercise 3
EXPLAIN ANALYZE SELECT * FROM orders o JOIN customers c ON o.customer_id = c.customer_id;

-- Exercise 4
CREATE INDEX idx_pay_type ON order_payments(payment_type);
```
</details>
