-- =============================================================
-- 🖥️ SQL VIEWS FOR POWER BI GROCERY LOGISTICS DASHBOARDS
-- =============================================================

-- -------------------------------------------------------------
-- View 1: Real-time Grocery Stock Health & Alerts
-- -------------------------------------------------------------
CREATE VIEW IF NOT EXISTS v_grocery_stock_health AS
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    i.stock_quantity,
    i.reorder_level,
    i.status,
    i.warehouse_location,
    CASE 
        WHEN i.stock_quantity = 0 THEN 'Out of Stock'
        WHEN i.stock_quantity <= i.reorder_level THEN 'Reorder Required'
        WHEN i.stock_quantity > (i.reorder_level * 3) THEN 'Overstock Warning'
        ELSE 'Healthy'
    END AS stock_health_status,
    CASE 
        WHEN i.status = 'Discontinued' AND i.stock_quantity > 0 THEN 'Clearance Action Required'
        ELSE 'Normal Operations'
    END AS operation_alert
FROM products p
JOIN inventory i ON p.product_id = i.product_id;


-- -------------------------------------------------------------
-- View 2: Supplier Performance Metrics (Transactional)
-- -------------------------------------------------------------
CREATE VIEW IF NOT EXISTS v_supplier_performance AS
SELECT 
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT p.product_id) AS total_skus_supplied,
    SUM(i.stock_quantity) AS total_stock_on_hand,
    ROUND(SUM(i.stock_quantity * p.unit_price), 2) AS total_stock_value_usd,
    COALESCE(SUM(sh.quantity), 0) AS total_units_sold,
    ROUND(COALESCE(SUM(sh.quantity * sh.sale_price), 0), 2) AS total_revenue_generated_usd,
    ROUND(AVG(i.inventory_turnover_rate), 2) AS avg_turnover_rate
FROM suppliers s
JOIN products p ON s.supplier_id = p.supplier_id
JOIN inventory i ON p.product_id = i.product_id
LEFT JOIN sales_history sh ON p.product_id = sh.product_id
GROUP BY s.supplier_id, s.supplier_name;


-- -------------------------------------------------------------
-- View 3: Product Category Performance Overview (Transactional)
-- -------------------------------------------------------------
CREATE VIEW IF NOT EXISTS v_category_performance AS
SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) AS total_skus,
    SUM(i.stock_quantity) AS total_units_on_hand,
    ROUND(SUM(i.stock_quantity * p.unit_price), 2) AS total_stock_value_usd,
    COALESCE(SUM(sh.quantity), 0) AS total_sales_volume,
    ROUND(COALESCE(SUM(sh.quantity * sh.sale_price), 0), 2) AS total_sales_revenue_usd,
    ROUND(AVG(i.inventory_turnover_rate), 2) AS avg_turnover_rate
FROM products p
JOIN inventory i ON p.product_id = i.product_id
LEFT JOIN sales_history sh ON p.product_id = sh.product_id
GROUP BY p.category;
