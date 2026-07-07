-- ========================================================
-- 🏢 NORMALIZED GROCERY INVENTORY DATABASE SCHEMA (DDL)
-- ========================================================

-- Drop tables if they exist
DROP TABLE IF EXISTS sales_history;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;

-- 1. Suppliers Table
CREATE TABLE suppliers (
    supplier_id TEXT PRIMARY KEY,
    supplier_name TEXT NOT NULL
);

-- 2. Products Table
CREATE TABLE products (
    product_id TEXT PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    unit_price REAL NOT NULL,
    supplier_id TEXT NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- 3. Inventory Table
CREATE TABLE inventory (
    product_id TEXT PRIMARY KEY,
    stock_quantity INTEGER NOT NULL,
    reorder_level INTEGER NOT NULL,
    reorder_quantity INTEGER NOT NULL,
    date_received TEXT,
    last_order_date TEXT,
    expiration_date TEXT,
    warehouse_location TEXT,
    sales_volume INTEGER NOT NULL,
    inventory_turnover_rate REAL NOT NULL,
    status TEXT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 4. Sales History Table (Transactional)
CREATE TABLE sales_history (
    sale_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id TEXT NOT NULL,
    sale_date TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    sale_price REAL NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
