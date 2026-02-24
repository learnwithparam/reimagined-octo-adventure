# Chapter 08: Subqueries and CTEs

As your analysis becomes more complex, you'll need ways to break down your queries into manageable pieces. `Subqueries` and `Common Table Expressions (CTEs)` allow you to use the result of one query within another.

## 8.1 Scalar Subqueries — Return a Single Value

A scalar subquery returns exactly one value (one row and one column). It's often used in `SELECT` or `WHERE` clauses for comparisons.

```sql
-- Find items priced above the overall average
SELECT
    order_id,
    product_id,
    price
FROM order_items
WHERE price > (SELECT AVG(price) FROM order_items)
ORDER BY price DESC
LIMIT 10;
```

## 8.2 Subqueries in WHERE — Filtering with Lists

You can use subqueries to generate a list of values for the `IN` operator.

```sql
-- Find orders from customers in São Paulo state
SELECT
    order_id,
    order_status
FROM orders
WHERE customer_id IN (
    SELECT customer_id
    FROM customers
    WHERE customer_state = 'SP'
)
LIMIT 10;
```

## 8.3 EXISTS — Checking for Existence

The `EXISTS` operator is used to test for the existence of any record in a subquery. It's often more efficient than `IN` for large data sets.

```sql
-- Find customers who have placed at least one order
SELECT
    c.customer_id,
    c.customer_city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
LIMIT 10;
```

## 8.4 CTEs — Common Table Expressions

CTEs provide a way to write auxiliary statements for use in a larger query. They are defined using the `WITH` clause and are generally more readable and maintainable than subqueries.

```sql
-- Seller performance using a CTE
WITH seller_metrics AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS num_orders,
        SUM(price)               AS total_revenue
    FROM order_items
    GROUP BY seller_id
)
SELECT
    s.seller_id,
    sm.num_orders,
    sm.total_revenue
FROM seller_metrics sm
JOIN sellers s ON sm.seller_id = s.seller_id
ORDER BY sm.total_revenue DESC
LIMIT 10;
```

## 8.5 Chained CTEs — Multi-Step Analysis

You can define multiple CTEs in a single `WITH` clause, allowing for complex, multi-step data transformations.

```sql
WITH customer_spending AS (
    SELECT
        o.customer_id,
        SUM(p.payment_value) AS total_spent
    FROM orders o
    JOIN order_payments p ON o.order_id = p.order_id
    GROUP BY 1
),
spending_tiers AS (
    SELECT
        customer_id,
        CASE
            WHEN total_spent >= 1000 THEN 'High Value'
            WHEN total_spent >= 300  THEN 'Medium Value'
            ELSE 'Low Value'
        END AS tier
    FROM customer_spending
)
SELECT
    tier,
    COUNT(*) AS num_customers,
    AVG(total_spent) AS average_tier_spending
FROM spending_tiers
GROUP BY 1;
```

---

## Exercises

1.  Find all orders whose total payment value is above the average payment value.
2.  Using `EXISTS`, find sellers who have sold items priced above 1000 BRL.
3.  Write a CTE that calculates the total revenue per product category, then select the top 10 categories.
4.  Write a chained CTE analysis:
    - CTE 1: Calculate each seller's total revenue.
    - CTE 2: Classify sellers as 'Top' (>10k), 'Mid' (1k-10k), 'Low' (<1k).
    - Final: Count sellers in each tier.

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
SELECT order_id, SUM(payment_value) FROM order_payments GROUP BY 1 HAVING SUM(payment_value) > (SELECT AVG(payment_value) FROM order_payments);

-- Exercise 2
SELECT s.seller_id FROM sellers s WHERE EXISTS (SELECT 1 FROM order_items oi WHERE oi.seller_id = s.seller_id AND oi.price > 1000);

-- Exercise 3
WITH cat_rev AS (SELECT p.product_category_name, SUM(oi.price) AS total_revenue FROM order_items oi JOIN products p ON oi.product_id = p.product_id GROUP BY 1) SELECT * FROM cat_rev ORDER BY total_revenue DESC LIMIT 10;

-- Exercise 4
WITH rev AS (SELECT seller_id, SUM(price) AS r FROM order_items GROUP BY 1), tiers AS (SELECT seller_id, CASE WHEN r >= 10000 THEN 'Top' WHEN r >= 1000 THEN 'Mid' ELSE 'Low' END AS t FROM rev) SELECT t, COUNT(*) FROM tiers GROUP BY 1;
```
</details>
