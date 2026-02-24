# Chapter 17: Advanced Indexing

Indexes are critical for large-scale production databases. While simple indexes provide a baseline, advanced indexing techniques allow you to handle specific query patterns with extreme efficiency.

> [!WARNING]
> These examples require a large dataset to demonstrate a measurable performance difference. Techniques like `EXPLAIN ANALYZE` are used to verify index usage.

## 17.1 Composite Indexes (Multi-Column)

A composite index includes multiple columns in a single index structure. This is highly effective when you frequently filter or sort by multiple fields simultaneously.

**Important Rule:** The order of columns matters! An index on `(A, B)` helps queries filtering by `A` or `(A AND B)`, but NOT queries filtering only by `B`.

```sql
-- Optimal for queries filtering by both purchase date and status
CREATE INDEX idx_orders_date_status
ON orders(order_purchase_timestamp, order_status);
```

## 17.2 Partial Indexes

A partial index includes only a subset of the table's rows based on a `WHERE` condition. This saves significant disk space and memory when you frequently query a specific subset of data.

```sql
-- An index specifically for canceled orders
CREATE INDEX idx_orders_canceled
ON orders(order_status)
WHERE order_status = 'canceled';
```

## 17.3 Expression-Based Indexes

Standard indexes store the raw values of a column. If you frequently use a function in your `WHERE` clause (like `LOWER()`), a standard index will be bypassed. An expression index stores the *result* of that function.

```sql
-- Standard index Bypassed for: WHERE LOWER(city) = 'sao paulo'
-- Fixed with an Expression Index:
CREATE INDEX idx_city_lower ON customers(LOWER(customer_city));
```

---

## Exercises

1.  A dashboard frequently filters for delayed shipments (where `delivered_date > estimated_date`). Create the most efficient partial index for this specific case.
2.  Explain why an index on `(last_name, first_name)` will not help a query filtering only by `first_name`.
3.  Use `EXPLAIN ANALYZE` to compare a range query with a categorical filter.
4.  When would you use an expression index instead of a standard one?

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
CREATE INDEX idx_delayed ON orders(order_id) WHERE order_delivered_customer_date > order_estimated_delivery_date;

-- Exercise 2
-- B-Tree indexes are sorted like a telephone directory. You can find "Smith, John" if you know "Smith", but finding all "Johns" requires looking through every page because their last names are scattered.

-- Exercise 3
EXPLAIN ANALYZE SELECT * FROM orders WHERE order_purchase_timestamp BETWEEN '2018-01-01' AND '2018-01-02';

-- Exercise 4
-- Use an expression index whenever your WHERE clause consistently applies a transformation to a column (like LOWER(), EXTRACT(), or casting).
```
</details>