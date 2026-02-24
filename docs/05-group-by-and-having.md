# Chapter 05: GROUP BY and HAVING

Aggregates are powerful, but they are often more useful when applied to specific subsets of data. `GROUP BY` allows you to split your data into groups and perform calculations on each group independently. `HAVING` allows you to filter those groups based on the result of an aggregate function.

## 5.1 Basic GROUP BY

`GROUP BY` collapses multiple rows into a single summary row for each unique value in the grouped column.

```sql
-- How many orders per status?
SELECT
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;
```

## 5.2 Grouping with Multiple Aggregates

You can calculate multiple statistics for each group at the same time.

```sql
-- Revenue by payment type
SELECT
    payment_type,
    COUNT(*)           AS num_payments,
    SUM(payment_value) AS total_value,
    AVG(payment_value) AS avg_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_value DESC;
```

## 5.3 Multi-Column GROUP BY

You can group by multiple columns to get a more granular breakdown of your data.

```sql
-- Orders per status per state
SELECT
    c.customer_state,
    o.order_status,
    COUNT(*) AS order_count
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state, o.order_status
ORDER BY c.customer_state, order_count DESC;
```

## 5.4 Filtering Groups with HAVING

The `HAVING` clause is used to filter groups *after* the aggregation has occurred.

```sql
-- States with more than 5,000 customers
SELECT
    customer_state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY customer_state
HAVING COUNT(*) > 5000
ORDER BY customer_count DESC;
```

## 5.5 WHERE vs HAVING

Understanding the difference between `WHERE` and `HAVING` is critical:
-   `WHERE` filters individual rows **before** they are grouped.
-   `HAVING` filters aggregated groups **after** they have been formed.

```sql
-- Find states where delivered orders average > 200 BRL
SELECT
    c.customer_state,
    COUNT(*)                AS num_orders,
    AVG(p.payment_value)    AS avg_payment
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'             -- Filters rows
GROUP BY c.customer_state
HAVING AVG(p.payment_value) > 200              -- Filters groups
ORDER BY avg_payment DESC;
```

## 5.6 Real-World Analytics Pattern

A common pattern is to filter out categories with too little data to ensure your conclusions are statistically significant.

```sql
-- Average review score by product category (top rated)
SELECT
    p.product_category_name,
    COUNT(*)            AS num_reviews,
    AVG(r.review_score) AS avg_score
FROM order_reviews r
JOIN orders o ON r.order_id = o.order_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
HAVING COUNT(*) > 50                -- Filter categories with < 50 reviews
ORDER BY avg_score DESC
LIMIT 10;
```

---

## Exercises

1.  How many payments were made with each payment type? Order by count descending.
2.  What is the average price per product category? Show only categories with avg price > 200.
3.  Which states have more than 100 sellers?
4.  What is the total payment value by payment type? Also show the percentage of total.
5.  Find the top 5 cities with the most sellers.
6.  What is the average number of installments per payment type? Exclude payment types with fewer than 100 transactions.

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
SELECT payment_type, COUNT(*) FROM order_payments GROUP BY payment_type ORDER BY 2 DESC;

-- Exercise 2
SELECT p.product_category_name, AVG(oi.price) FROM order_items oi JOIN products p ON oi.product_id = p.product_id GROUP BY 1 HAVING AVG(oi.price) > 200 ORDER BY 2 DESC;

-- Exercise 3
SELECT seller_state, COUNT(*) FROM sellers GROUP BY 1 HAVING COUNT(*) > 100;

-- Exercise 4
SELECT payment_type, SUM(payment_value), ROUND(100.0 * SUM(payment_value) / (SELECT SUM(payment_value) FROM order_payments), 2) FROM order_payments GROUP BY 1;

-- Exercise 5
SELECT seller_city, COUNT(*) FROM sellers GROUP BY 1 ORDER BY 2 DESC LIMIT 5;

-- Exercise 6
SELECT payment_type, AVG(payment_installments) FROM order_payments GROUP BY 1 HAVING COUNT(*) >= 100;
```
</details>
