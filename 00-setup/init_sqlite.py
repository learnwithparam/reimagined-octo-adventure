"""
SQLite Database Initialization for SQL Masterclass

Loads the Olist E-Commerce CSV files into a local SQLite database.
Run this from the sql-masterclass directory:

    python3 00-setup/init_sqlite.py
"""

import sqlite3
import csv
import os
import glob

DB_NAME = "ecommerce.db"
DATA_DIR = "data"

# Mapping: CSV filename pattern → table name
TABLE_MAP = {
    "olist_customers_dataset.csv": "customers",
    "olist_sellers_dataset.csv": "sellers",
    "olist_products_dataset.csv": "products",
    "product_category_name_translation.csv": "product_category_name_translation",
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_geolocation_dataset.csv": "geolocation",
}


def init_db():
    """Initialize the SQLite database from CSV files."""

    if os.path.exists(DB_NAME):
        os.remove(DB_NAME)
        print(f"🗑️  Removed existing database: {DB_NAME}")

    # Run the DDL script first
    conn = sqlite3.connect(DB_NAME)
    ddl_path = os.path.join("00-setup", "create_tables.sql")
    if os.path.exists(ddl_path):
        with open(ddl_path, "r") as f:
            conn.executescript(f.read())
        print(f"✅ Executed DDL: {ddl_path}")

    # Load each CSV
    csv_files = glob.glob(os.path.join(DATA_DIR, "*.csv"))
    if not csv_files:
        print(f"❌ No CSV files found in {DATA_DIR}/")
        print(f"   Run: make setup-data")
        conn.close()
        return

    for filepath in sorted(csv_files):
        filename = os.path.basename(filepath)
        table_name = TABLE_MAP.get(filename)
        if not table_name:
            print(f"⏭️  Skipping unknown file: {filename}")
            continue

        try:
            with open(filepath, "r", encoding="utf-8-sig") as f:
                reader = csv.reader(f)
                headers = next(reader)
                placeholders = ", ".join(["?"] * len(headers))
                insert_sql = f"INSERT INTO {table_name} VALUES ({placeholders})"

                rows = list(reader)
                conn.executemany(insert_sql, rows)
                conn.commit()
                print(f"✅ Loaded: {filename} → {table_name} ({len(rows):,} rows)")

        except Exception as e:
            print(f"❌ Error loading {filename}: {e}")

    # Verify
    print("\n🔍 Verification:")
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;")
    tables = cursor.fetchall()
    for (tbl,) in tables:
        cursor.execute(f"SELECT COUNT(*) FROM {tbl}")
        count = cursor.fetchone()[0]
        print(f"   {tbl}: {count:,} rows")

    conn.close()
    print(f"\n✨ Database ready: {DB_NAME}")


if __name__ == "__main__":
    init_db()
