# Chapter 03: Sorting and DISTINCT

By default, databases do not guarantee the order of results. To organize your data clearly, you must use `ORDER BY`. Additionally, you'll often need to remove duplicate rows from your results, which is where `DISTINCT` comes in.

## 3.1 ORDER BY — Ascending (Default)

The `ORDER BY` clause sorts your results. `ASC` (ascending) is the default order.

```sql
-- Show the cheapest items first
SELECT
    order_id,
    product_id,
    price
FROM order_items
ORDER BY price
LIMIT 10;
```

## 3.2 ORDER BY — Descending

Use `DESC` to sort from highest to lowest or latest to earliest.

```sql
-- Show the most expensive items
SELECT
    order_id,
    product_id,
    price
FROM order_items
ORDER BY price DESC
LIMIT 10;

-- Most recent orders first
SELECT
    order_id,
    order_status,
    order_purchase_timestamp
FROM orders
ORDER BY order_purchase_timestamp DESC
LIMIT 10;
```

## 3.3 Multi-Column Sorting

You can sort by multiple columns. The database sorts by the first column, then uses subsequent columns to break ties.

```sql
-- Sort by state first, then by city within each state
SELECT DISTINCT
    customer_state,
    customer_city
FROM customers
ORDER BY customer_state ASC, customer_city ASC
LIMIT 20;
```

## 3.4 Sorting with Expressions

You can sort by the result of a calculation directly.

```sql
-- Sort by total cost (price + freight)
SELECT
    order_id,
    price,
    freight_value,
    price + freight_value AS total_cost
FROM order_items
ORDER BY total_cost DESC
LIMIT 10;
```

## 3.5 DISTINCT — Removing Duplicates

The `DISTINCT` keyword ensures that only unique rows are returned in the result set.

```sql
-- What order statuses exist?
SELECT DISTINCT order_status
FROM orders;
```

## 3.6 COUNT(DISTINCT) — Counting Unique Values

You can combine `COUNT` and `DISTINCT` to find the number of unique entries in a column.

```sql
-- How many unique customers?
SELECT COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- How many distinct states have customers?
SELECT COUNT(DISTINCT customer_state) AS states_with_customers
FROM customers;
```

## 3.7 Combining Everything

```sql
-- Top 10 most expensive boleto payments
SELECT
    order_id,
    payment_type,
    payment_value
FROM order_payments
WHERE payment_type = 'boleto'
ORDER BY payment_value DESC
LIMIT 10;
```

---

## Exercises

1.  Show the 10 heaviest products (by `product_weight_g`, descending).
2.  How many DISTINCT product categories exist?
3.  Show all unique customer states, ordered alphabetically.
4.  Find the 10 highest payment values.
5.  How many distinct cities are there among customers?
6.  Show the 15 most recent orders that were canceled.

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
SELECT product_id, product_weight_g FROM products WHERE product_weight_g IS NOT NULL ORDER BY product_weight_g DESC LIMIT 10;

-- Exercise 2
SELECT COUNT(DISTINCT product_category_name) FROM products;

-- Exercise 3
SELECT DISTINCT customer_state FROM customers ORDER BY customer_state;

-- Exercise 4
SELECT order_id, payment_type, payment_value FROM order_payments ORDER BY payment_value DESC LIMIT 10;

-- Exercise 5
SELECT COUNT(DISTINCT customer_city) FROM customers;

-- Exercise 6
SELECT order_id, order_status, order_purchase_timestamp FROM orders WHERE order_status = 'canceled' ORDER BY order_purchase_timestamp DESC LIMIT 15;
```
</details>
