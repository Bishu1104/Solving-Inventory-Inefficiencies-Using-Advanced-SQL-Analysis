# 🏢 Project Plan: Grocery Inventory & Sales SQL Analysis
**Inventory Optimization, Relational Database Schema Normalization, and Power BI Ingestion**

---

## 📌 1. Project Goal & Objectives

This project analyzes the grocery inventory and sales dataset using an SQL-based database structure to solve inventory inefficiencies, improve query speeds, and support logistics decisions.

The main objectives are:
1. **Prevent Stockouts & Overstock**: Calculate safety stock, reorder levels, and sales metrics using advanced SQL queries on the actual grocery dataset.
2. **Normalize and Optimize Schema (Goal: 40%+ Speedup)**: Take the flat CSV dataset and normalize it into a 3rd Normal Form (3NF) relational structure (`suppliers`, `products`, `inventory`). Apply indexing on join keys (`supplier_id`, `product_id`) and measure the execution performance.
3. **Establish Power BI Views**: Build SQL views for reporting inventory status (`Stockout Risk`, `Active`, `Reorder Required`) and supplier metrics.

---

## 📊 2. Database Normalization & Schema Design

The original dataset is a flat CSV containing duplicate supplier and product attributes. We normalize this into a clean relational star schema:

### Normalized Tables
1. **`suppliers`**:
   - `supplier_id` (TEXT, PK): Unique ID for each supplier.
   - `supplier_name` (TEXT): Name of the supplier.
2. **`products`**:
   - `product_id` (TEXT, PK): Unique SKU.
   - `product_name` (TEXT): Description of the grocery item.
   - `category` (TEXT): Category grouping (e.g., Beverages, Dairy, Bakery).
   - `unit_price` (REAL): Cost of a single product unit.
   - `supplier_id` (TEXT, FK): Links to the supplier.
3. **`inventory`**:
   - `product_id` (TEXT, PK, FK): Reference to the product.
   - `stock_quantity` (INTEGER): On-hand units.
   - `reorder_level` (INTEGER): Threshold trigger level.
   - `reorder_quantity` (INTEGER): Standard replenishment quantity.
   - `date_received` (TEXT): Date stock was last received.
   - `last_order_date` (TEXT): Date of the last purchase PO.
   - `expiration_date` (TEXT): Expiry date for freshness control.
   - `warehouse_location` (TEXT): Warehouse physical coordinates.
   - `sales_volume` (INTEGER): Units sold.
   - `inventory_turnover_rate` (REAL): Turnover rate of the item.
   - `status` (TEXT): Item operational status (Active, Backordered, Discontinued).

### 🧬 Entity Relationship Diagram (ERD)
```mermaid
erDiagram
    suppliers {
        string supplier_id PK
        string supplier_name
    }
    products {
        string product_id PK
        string product_name
        string category
        float unit_price
        string supplier_id FK
    }
    inventory {
        string product_id PK, FK
        int stock_quantity
        int reorder_level
        int reorder_quantity
        string date_received
        string last_order_date
        string expiration_date
        string warehouse_location
        int sales_volume
        float inventory_turnover_rate
        string status
    }
    
    suppliers ||--o{ products : supplies
    products ||--|| inventory : tracks
```

---

## ⚡ 3. Indexing & Optimization Strategy

To ensure high-performance querying, we optimize the joins between `inventory`, `products`, and `suppliers`:
1. **Primary Key Indexes**: SQLite automatically indexes `supplier_id` and `product_id` in their respective tables.
2. **Secondary Indexing**: Create B-tree indexes on foreign keys and attributes queried in reporting views:
   - Index on `products(supplier_id)`
   - Index on `inventory(status)`
   - Composite index on `products(category, unit_price)`
3. **Performance Metrics**: Verify execution times for complex metrics joins before and after indexes.

---

## 📈 4. Advanced Inventory Calculations (SQL Queries)

### A. Safety Stock & Reorder Points
For groceries, out-of-stocks are critical. We compute Safety Stock and Reorder Points using standard replenishment formulas:
* **Reorder Level (ROP)**: Extracted directly from dataset.
* **Safety Stock Difference**: Current Stock vs Reorder Level.

### B. ABC Classification (Pareto Analysis)
Segment products into ABC categories based on their financial sales contribution:
- **Class A**: Top 80% of sales revenue (requires strict inventory control).
- **Class B**: Next 15% of sales revenue.
- **Class C**: Bottom 5% of sales revenue.

---

## 🖥️ 5. Power BI Ingestion Views
1. **`v_grocery_stock_health`**: Highlights item stockouts, backorders, and expiration warnings (items past expiry date).
2. **`v_supplier_logistics_performance`**: Aggregates average unit pricing, active product counts, and total sales volume per supplier.
3. **`v_category_metrics`**: Summary of performance by category (Beverages, Dairy, etc.) for high-level management dashboards.
