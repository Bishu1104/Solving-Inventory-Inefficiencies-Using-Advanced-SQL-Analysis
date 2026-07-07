-- =============================================================
-- 📈 INVENTORY OPTIMIZATION & MONITORING (GROCERY DATASET)
-- =============================================================

-- -------------------------------------------------------------
-- 1. ABC PARETO SKU SEGMENTATION (TRANSACTIONAL)
-- Segments products by revenue computed from sales history transactions:
-- 'A' - Top 80% (Core revenue drivers), 'B' - Next 15%, 'C' - Bottom 5%
-- -------------------------------------------------------------
WITH product_revenue AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(sh.quantity * sh.sale_price) AS sales_revenue
    FROM products p
    JOIN sales_history sh ON p.product_id = sh.product_id
    GROUP BY p.product_id, p.product_name, p.category
),
revenue_cumulative AS (
    SELECT 
        product_id,
        product_name,
        category,
        sales_revenue,
        SUM(sales_revenue) OVER(ORDER BY sales_revenue DESC) AS cum_rev,
        SUM(sales_revenue) OVER() AS total_rev
    FROM product_revenue
),
revenue_percentages AS (
    SELECT 
        product_id,
        product_name,
        category,
        sales_revenue,
        (cum_rev * 100.0 / total_rev) AS cum_pct
    FROM revenue_cumulative
)
SELECT 
    product_id,
    product_name,
    category,
    ROUND(sales_revenue, 2) AS sales_revenue,
    ROUND(cum_pct, 2) AS cumulative_percent,
    CASE 
        WHEN cum_pct <= 80.0 THEN 'A'
        WHEN cum_pct <= 95.0 THEN 'B'
        ELSE 'C'
    END AS abc_class
FROM revenue_percentages
ORDER BY sales_revenue DESC;


-- -------------------------------------------------------------
-- 2. REORDER ALERT & STOCKOUT ANALYSIS
-- Flags products that are below reorder level (Stockout Risk)
-- or are out of stock. Cuts stockouts by identifying critical triggers.
-- -------------------------------------------------------------
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    i.stock_quantity,
    i.reorder_level,
    (i.reorder_level - i.stock_quantity) AS stock_deficit,
    i.status,
    s.supplier_name
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE i.stock_quantity <= i.reorder_level AND i.status != 'Discontinued'
ORDER BY stock_deficit DESC;


-- -------------------------------------------------------------
-- 3. OVERSTOCK & CAPITAL EFFICIENCY ANALYSIS
-- Identifies slow-moving products with high holding capital.
-- Slow-moving products are defined by low Inventory Turnover Rate
-- and high on-hand capital value. Targets overstock reductions.
-- -------------------------------------------------------------
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    i.stock_quantity,
    ROUND(i.stock_quantity * p.unit_price, 2) AS holding_capital,
    i.inventory_turnover_rate,
    i.status
FROM inventory i
JOIN products p ON i.product_id = p.product_id
WHERE i.inventory_turnover_rate < 5.0 AND i.stock_quantity > i.reorder_level
ORDER BY holding_capital DESC;
