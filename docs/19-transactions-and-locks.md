# Chapter 19: Transactions & Locks

In a production environment, multiple people or applications often interact with the database simultaneously. Transactions and locks ensure that "race conditions" don't corrupt your data.

## 19.1 ACID Properties

Every transaction in a modern relational database like PostgreSQL follows the ACID principles:
- **Atomicity:** All-or-nothing execution.
- **Consistency:** Data remains valid according to schema rules.
- **Isolation:** Transactions don't interfere with each other.
- **Durability:** Committed changes persist even after a system crash.

## 19.2 Basic Transaction Control

Use `BEGIN` to start a transaction, `COMMIT` to save it, or `ROLLBACK` to undo it if something goes wrong.

```sql
BEGIN;
UPDATE balances SET amount = amount - 100 WHERE id = 1; -- Deduct from Alice
UPDATE balances SET amount = amount + 100 WHERE id = 2; -- Add to Bob
COMMIT; -- If both succeed, save. If query 2 fails, we ROLLBACK.
```

## 19.3 Row-Level Locking

If you are updating a specific row, you can lock it so no other application can modify it until your work is done.

```sql
BEGIN;
-- Lock the specific row for Bob
SELECT balance FROM user_balances WHERE user_id = 2 FOR UPDATE;

-- Other applications trying to 'FOR UPDATE' this row will HANG here
-- until our transaction commits or rolls back.

UPDATE user_balances SET balance = balance + 100 WHERE user_id = 2;
COMMIT;
```

## 19.4 Deadlocks

A deadlock happens when two transactions are each waiting for a lock held by the other. PostgreSQL automatically detects these cycles and kills one transaction to resolve the conflict.

---

## Exercises

1.  Explain the concept of "Atomicity" in your own words.
2.  Write a transaction block that attempts to move $50 between two accounts and roll back if a constraint is violated.
3.  Why is `SELECT ... FOR UPDATE` necessary in high-concurrency applications like banking or ticket sales?
4.  How does PostgreSQL resolve a deadlock?

<details>
<summary>Solutions</summary>

```sql
-- Exercise 1
-- Atomicity means a group of SQL statements either all happen together or none of them happen at all.

-- Exercise 2
BEGIN;
UPDATE user_balances SET balance = balance - 50 WHERE user_id = 1;
UPDATE user_balances SET balance = balance + 50 WHERE user_id = 2;
-- If an error happens (e.g., negative balance check), run:
ROLLBACK;
-- If all good, run:
COMMIT;

-- Exercise 3
-- It prevents "double-spending" or "over-selling." Without locks, two users could see that 1 ticket is left, both try to buy it at the exact same moment, and both succeed, resulting in an over-sold flight.

-- Exercise 4
-- It terminates one of the involved transactions with an error, allowing the other one to complete.
```
</details>