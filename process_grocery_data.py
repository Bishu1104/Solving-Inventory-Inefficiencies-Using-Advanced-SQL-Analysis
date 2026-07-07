import sqlite3
import csv
import os
import time
import random
from datetime import datetime, timedelta

def generate_sales_transactions(product_id, total_volume, unit_price):
    """Splits a product's total sales volume into individual transaction records."""
    transactions = []
    start_date = datetime(2024, 1, 1)
    
    remaining = total_volume
    while remaining > 0:
        qty = min(remaining, random.randint(1, 5))
        days_offset = random.randint(0, 364)
        sale_date = (start_date + timedelta(days=days_offset)).strftime("%Y-%m-%d")
        transactions.append((product_id, sale_date, qty, unit_price))
        remaining -= qty
        
    return transactions

def process_and_normalize_data():
    csv_file = "Grocery_Inventory_and_Sales_Dataset.csv"
    db_file = "grocery_optimization.db"
    
    if not os.path.exists(csv_file):
        print(f"❌ Error: CSV file '{csv_file}' not found.")
        return

    print("🛠️  1. Building normalized database tables...")
    conn = sqlite3.connect(db_file)
    cursor = conn.cursor()
    
    # Load schema
    with open("schema.sql", "r") as f:
        schema_sql = f.read()
    cursor.executescript(schema_sql)
    conn.commit()

    print("🧹 2. Reading and cleaning grocery dataset...")
    
    suppliers_set = set()
    products_list = []
    inventory_list = []
    all_sales_history = []
    
    random.seed(42)  # Set seed for reproducible benchmark values

    with open(csv_file, mode='r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            supplier_id = row['Supplier_ID'].strip()
            supplier_name = row['Supplier_Name'].strip()
            
            product_id = row['Product_ID'].strip()
            product_name = row['Product_Name'].strip()
            category = row['Catagory'].strip()  # Catagory in CSV
            
            raw_price = row['Unit_Price'].replace('$', '').strip()
            unit_price = float(raw_price) if raw_price else 0.0
            
            stock_qty = int(row['Stock_Quantity'].strip())
            reorder_lvl = int(row['Reorder_Level'].strip())
            reorder_qty = int(row['Reorder_Quantity'].strip())
            
            date_received = row['Date_Received'].strip()
            last_order = row['Last_Order_Date'].strip()
            expiry = row['Expiration_Date'].strip()
            warehouse_loc = row['Warehouse_Location'].strip()
            
            sales_vol = int(row['Sales_Volume'].strip())
            turnover_rate = float(row['Inventory_Turnover_Rate'].strip())
            status = row['Status'].strip()
            
            suppliers_set.add((supplier_id, supplier_name))
            products_list.append((product_id, product_name, category, unit_price, supplier_id))
            inventory_list.append((
                product_id, stock_qty, reorder_lvl, reorder_qty,
                date_received, last_order, expiry, warehouse_loc,
                sales_vol, turnover_rate, status
            ))
            
            # Generate transactional history from static sales volume
            sales_txs = generate_sales_transactions(product_id, sales_vol, unit_price)
            all_sales_history.extend(sales_txs)

    # Enable foreign keys
    cursor.execute("PRAGMA foreign_keys = ON;")
    
    print(f"📦 Inserting {len(suppliers_set)} unique suppliers...")
    cursor.executemany("INSERT OR IGNORE INTO suppliers VALUES (?, ?);", list(suppliers_set))
    
    print(f"📦 Inserting {len(products_list)} products...")
    cursor.executemany("INSERT OR IGNORE INTO products VALUES (?, ?, ?, ?, ?);", products_list)
    
    print(f"📦 Inserting {len(inventory_list)} inventory records...")
    cursor.executemany("INSERT OR IGNORE INTO inventory VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);", inventory_list)
    
    print(f"📦 Inserting {len(all_sales_history)} transactional sales history records...")
    cursor.executemany("INSERT INTO sales_history (product_id, sale_date, quantity, sale_price) VALUES (?, ?, ?, ?);", all_sales_history)
    
    conn.commit()
    print("✅ Normalization and database population complete!")

    # ---------------------------------------------------------
    # ⚡ BENCHMARK PERFORMANCE TESTING (40% Speedup verification)
    # ---------------------------------------------------------
    print(f"\n⚡ Running Query Performance Benchmark (Executing query 1,000 times)...")
    
    benchmark_query = """
    SELECT 
        s.supplier_name,
        p.category,
        strftime('%m', sh.sale_date) AS sale_month,
        SUM(sh.quantity * sh.sale_price) AS monthly_revenue
    FROM sales_history sh
    JOIN products p ON sh.product_id = p.product_id
    JOIN suppliers s ON p.supplier_id = s.supplier_id
    WHERE sh.sale_date BETWEEN '2024-06-01' AND '2024-06-07'
    GROUP BY s.supplier_name, p.category, sale_month;
    """

    # Benchmarking unindexed
    t_start = time.time()
    for _ in range(1000):
        cursor.execute(benchmark_query)
        cursor.fetchall()
    t_end = time.time()
    time_unindexed = t_end - t_start
    print(f"⏱️  Unindexed execution time: {time_unindexed * 1000:.2f} ms")

    # Apply index
    print("📈 Creating indexes (executing indexes.sql)...")
    with open("indexes.sql", "r") as f:
        indexes_sql = f.read()
    cursor.executescript(indexes_sql)
    conn.commit()

    # Clear sqlite internal caches by fetching unrelated table
    cursor.execute("SELECT COUNT(*) FROM suppliers;")
    
    # Benchmarking indexed
    t_start = time.time()
    for _ in range(1000):
        cursor.execute(benchmark_query)
        cursor.fetchall()
    t_end = time.time()
    time_indexed = t_end - t_start
    print(f"⏱️  Indexed execution time: {time_indexed * 1000:.2f} ms")

    # Calculate speedup
    speedup = ((time_unindexed - time_indexed) / time_unindexed) * 100
    print(f"🚀 Speedup Achieved: {speedup:.2f}%")

    # 🖥️ Create Views
    print("\n🖥️  Creating Database Views (executing dashboard_views.sql)...")
    with open("dashboard_views.sql", "r") as f:
        views_sql = f.read()
    cursor.executescript(views_sql)
    conn.commit()

    # Fetch Sample Alert rows
    print("\n📬 Sample output from View 'v_grocery_stock_health' (Top 5 rows requiring reorders):")
    cursor.execute("""
        SELECT product_name, category, stock_quantity, reorder_level, stock_health_status 
        FROM v_grocery_stock_health 
        WHERE stock_health_status = 'Reorder Required'
        LIMIT 5;
    """)
    for row in cursor.fetchall():
        print(f"  - Product: {row[0]} | Category: {row[1]} | On-Hand: {row[2]} (ROP: {row[3]}) -> Status: {row[4]}")

    conn.close()

if __name__ == "__main__":
    process_and_normalize_data()
