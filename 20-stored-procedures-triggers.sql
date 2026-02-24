-- ============================================================
-- SQL Masterclass
-- Chapter 20: Stored Procedures & Triggers
-- ============================================================
-- Level: Expert
-- Dependencies: PostgreSQL, PL/pgSQL
-- 
-- Concepts Covered:
-- 1. Custom User-Defined Functions (UDFs)
-- 2. Procedural Logic (Variables, Control Flow)
-- 3. Audit Logging with Triggers
-- ============================================================

-- ============================================================
-- 1. Building Custom Functions (UDFs)
-- ============================================================
-- Sometimes you repeat complex logic so often that you wish
-- it was a built-in function like `LOWER()` or `SUM()`.
-- You can build them!

-- Let's build a function that dynamically categorizes user
-- feedback text based on the length, returning a simple Enum string.

CREATE OR REPLACE FUNCTION categorize_review_length(message_text TEXT)
RETURNS VARCHAR AS $$
BEGIN
    -- This is PL/pgSQL procedural block
    IF message_text IS NULL THEN
        RETURN 'No Comment Found';
    ELSIF LENGTH(message_text) < 10 THEN
        RETURN 'Very Short';
    ELSIF LENGTH(message_text) < 50 THEN
        RETURN 'Short';
    ELSIF LENGTH(message_text) < 150 THEN
        RETURN 'Detailed';
    ELSE
        RETURN 'Extremely Long';
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Test the newly minted function directly in a SELECT!
SELECT 
    review_id,
    review_comment_message,
    categorize_review_length(review_comment_message) AS parsed_length
FROM order_reviews
WHERE review_comment_message IS NOT NULL
LIMIT 10;


-- ============================================================
-- 2. Audit Triggers
-- ============================================================
-- Triggers physically attach to tables. When an application
-- updates a row, the Trigger fires a function automatically.
--
-- This is how modern banks track WHO changed an account balance,
-- creating an unbreakable audit trail!

-- 2a. Create the empty Audit Table
DROP TABLE IF EXISTS customer_audit_log;
CREATE TABLE customer_audit_log (
    audit_id SERIAL PRIMARY KEY,
    customer_id VARCHAR(64),
    old_city VARCHAR(100),
    new_city VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    db_user VARCHAR(100) DEFAULT CURRENT_USER
);

-- 2b. Write the Trigger Function
-- Note: Trigger functions have access to the magic variables `OLD` and `NEW`,
-- which contain the pre-update and post-update row values!
CREATE OR REPLACE FUNCTION log_customer_city_change()
RETURNS TRIGGER AS $$
BEGIN
    -- Only log if the city actually changed
    IF OLD.customer_city IS DISTINCT FROM NEW.customer_city THEN
        INSERT INTO customer_audit_log(customer_id, old_city, new_city)
        VALUES (OLD.customer_id, OLD.customer_city, NEW.customer_city);
    END IF;
    
    -- Triggers must always return the NEW row so the update can proceed
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- 2c. Attach the Trigger to the Table
DROP TRIGGER IF EXISTS trg_customer_city_audit ON customers;

CREATE TRIGGER trg_customer_city_audit
AFTER UPDATE ON customers
FOR EACH ROW
EXECUTE FUNCTION log_customer_city_change();


-- ============================================================
-- 3. Testing the Trigger
-- ============================================================
-- Watch carefully! We are ONLY running an UPDATE query.
-- Because of the trigger, Postgres will secretly run an INSERT
-- into our audit table beneath the hood!

-- Find a customer
-- SELECT customer_id, customer_city FROM customers LIMIT 1;
-- 06b8999e2fba1a1fbc88 | franca

-- Update their city
UPDATE customers 
SET customer_city = 'sao paulo'
WHERE customer_id = '06b8999e2fba1a1fbc88';

UPDATE customers 
SET customer_city = 'rio de janeiro'
WHERE customer_id = '06b8999e2fba1a1fbc88';

-- Verify the unbreakable Audit Trail was updated automatically!
SELECT * FROM customer_audit_log;

-- Revert the test change
UPDATE customers 
SET customer_city = 'franca'
WHERE customer_id = '06b8999e2fba1a1fbc88';
