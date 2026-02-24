-- ============================================================
-- SQL Masterclass — PostgreSQL Setup
-- ============================================================
-- This script creates all tables with proper PostgreSQL types
-- and loads data from CSV files.
-- 
-- Usage:
--   psql -h localhost -U postgres -d ecommerce -f create_tables_postgres.sql
-- ============================================================

-- Schema is public by default

-- ============================================================
-- 1. CUSTOMERS
-- ============================================================
DROP TABLE IF EXISTS customers CASCADE;
CREATE TABLE customers (
    customer_id              VARCHAR(64) PRIMARY KEY,
    customer_unique_id       VARCHAR(64) NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city            VARCHAR(100),
    customer_state           CHAR(2)
);

-- ============================================================
-- 2. SELLERS
-- ============================================================
DROP TABLE IF EXISTS sellers CASCADE;
CREATE TABLE sellers (
    seller_id              VARCHAR(64) PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10),
    seller_city            VARCHAR(100),
    seller_state           CHAR(2)
);

-- ============================================================
-- 3. PRODUCTS
-- ============================================================
DROP TABLE IF EXISTS products CASCADE;
CREATE TABLE products (
    product_id                 VARCHAR(64) PRIMARY KEY,
    product_category_name      VARCHAR(100),
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         SMALLINT,
    product_weight_g           INTEGER,
    product_length_cm          SMALLINT,
    product_height_cm          SMALLINT,
    product_width_cm           SMALLINT
);

-- ============================================================
-- 4. PRODUCT CATEGORY NAME TRANSLATION
-- ============================================================
DROP TABLE IF EXISTS product_category_name_translation CASCADE;
CREATE TABLE product_category_name_translation (
    product_category_name         VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

-- ============================================================
-- 5. ORDERS
-- ============================================================
DROP TABLE IF EXISTS orders CASCADE;
CREATE TABLE orders (
    order_id                      VARCHAR(64) PRIMARY KEY,
    customer_id                   VARCHAR(64) REFERENCES customers(customer_id),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

-- ============================================================
-- 6. ORDER ITEMS
-- ============================================================
DROP TABLE IF EXISTS order_items CASCADE;
CREATE TABLE order_items (
    order_id            VARCHAR(64) REFERENCES orders(order_id),
    order_item_id       SMALLINT,
    product_id          VARCHAR(64) REFERENCES products(product_id),
    seller_id           VARCHAR(64) REFERENCES sellers(seller_id),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

-- ============================================================
-- 7. ORDER PAYMENTS
-- ============================================================
DROP TABLE IF EXISTS order_payments CASCADE;
CREATE TABLE order_payments (
    order_id             VARCHAR(64) REFERENCES orders(order_id),
    payment_sequential   SMALLINT,
    payment_type         VARCHAR(30),
    payment_installments SMALLINT,
    payment_value        NUMERIC(10,2)
);

-- ============================================================
-- 8. ORDER REVIEWS
-- ============================================================
DROP TABLE IF EXISTS order_reviews CASCADE;
CREATE TABLE order_reviews (
    review_id                VARCHAR(64),
    order_id                 VARCHAR(64) REFERENCES orders(order_id),
    review_score             SMALLINT CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title     TEXT,
    review_comment_message   TEXT,
    review_creation_date     TIMESTAMP,
    review_answer_timestamp  TIMESTAMP
);

-- ============================================================
-- 9. GEOLOCATION
-- ============================================================
DROP TABLE IF EXISTS geolocation CASCADE;
CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat             DOUBLE PRECISION,
    geolocation_lng             DOUBLE PRECISION,
    geolocation_city            VARCHAR(100),
    geolocation_state           CHAR(2)
);

-- ============================================================
-- LOAD DATA FROM CSV FILES
-- ============================================================
-- Adjust the path below to match your data directory.
-- Run from the sql-masterclass directory:
--
-- \copy customers FROM 'data/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy sellers FROM 'data/olist_sellers_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy products FROM 'data/olist_products_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy product_category_name_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true);
-- \copy orders FROM 'data/olist_orders_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy order_items FROM 'data/olist_order_items_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy order_payments FROM 'data/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy order_reviews FROM 'data/olist_order_reviews_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');
-- \copy geolocation FROM 'data/olist_geolocation_dataset.csv' WITH (FORMAT csv, HEADER true, QUOTE '"');

-- ============================================================
-- VERIFY
-- ============================================================
-- SELECT 'customers' AS tbl, COUNT(*) FROM customers
-- UNION ALL SELECT 'orders', COUNT(*) FROM orders
-- UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
-- UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
-- UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
-- UNION ALL SELECT 'products', COUNT(*) FROM products
-- UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
-- UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
-- UNION ALL SELECT 'translations', COUNT(*) FROM product_category_name_translation;
