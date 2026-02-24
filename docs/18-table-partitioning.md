# Chapter 18: Table Partitioning

When tables reach millions or billions of rows, standard indexing often isn't enough. Table partitioning is a technique that splits a large table into smaller, more manageable physical pieces, called partitions, while logically appearing as a single table.

> [!WARNING]
> This is an expert-level feature in PostgreSQL. It is transparent to your application but requires careful planning by the data architect.

## 18.1 Why Partition?

1.  **Query Performance:** The database can skip entire partitions that don't match the query filter (this is called "Partition Pruning").
2.  **Maintenance:** It's much faster to drop a single partition than to run a massive `DELETE` command.
3.  **Organization:** Naturally groups data by logic such as time (years/months) or geography (regions).

## 18.2 Creating Partitioned Tables

PostgreSQL supports "Declarative Partitioning" where you define a parent table and then attach child partitions.

```sql
-- 1. Create the parent table
CREATE TABLE orders_partitioned (
    order_id VARCHAR(64),
    order_purchase_timestamp TIMESTAMP
) PARTITION BY RANGE (order_purchase_timestamp);

-- 2. Create and attach partitions
CREATE TABLE orders_2018 PARTITION OF orders_partitioned
    FOR VALUES FROM ('2018-01-01') TO ('2019-01-01');
```

## 18.3 Partition Pruning in Action

When you query the parent table, the PostgreSQL planner is smart enough to only scan the relevant partitions.

```sql
EXPLAIN ANALYZE
SELECT COUNT(*) FROM orders_partitioned
WHERE order_purchase_timestamp BETWEEN '2018-01-01' AND '2018-01-31';
-- The output will show that ONLY orders_2018 was scanned.
```

## 18.4 Managing Partitions (Detach and Drop)

Instead of running heavy `DELETE` operations for data retention policies, you can simply detach and drop an entire partition.

```sql
-- Instant removal from the main table
ALTER TABLE orders_partitioned DETACH PARTITION orders_2016;

-- Delete the physical file permanently
DROP TABLE orders_2016;
```

---

## Exercises

1.  Your company decides to store 2019 data. Create a new partition for `orders_2019` extending from `2019-01-01` to `2020-01-01`.
2.  What is "Partition Pruning," and why does it make queries faster?
3.  Compare the performance of a `DELETE` operation vs. a `DROP PARTITION` on a 100GB table.
4.  Can you partition a table by something other than a date range? (e.g., specific values like `customer_state`).

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
CREATE TABLE orders_2019 PARTITION OF orders_partitioned FOR VALUES FROM ('2019-01-01') TO ('2020-01-01');

-- Exercise 2
-- Partition Pruning is when the query planner automatically ignores partitions that cannot possibly contain data matching the WHERE clause. It reduces I/O by only reading the relevant files.

-- Exercise 3
-- DELETE requires row-by-row logging and locks, taking hours. DROP PARTITION is an instantaneous file deletion.

-- Exercise 4
-- Yes! This is called LIST partitioning. You could partition by range (dates), list (states), or hash (random distribution).
```
</details>