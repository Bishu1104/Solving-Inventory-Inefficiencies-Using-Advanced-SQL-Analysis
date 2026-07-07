-- ========================================================
-- ⚡ DATABASE INDEXING STRATEGY FOR GROCERY OPTIMIZATION
-- ========================================================

-- Indexes for optimizing Foreign Key joins
CREATE INDEX IF NOT EXISTS idx_products_supplier_id ON products(supplier_id);
CREATE INDEX IF NOT EXISTS idx_sales_history_product_id ON sales_history(product_id);

-- Indexes for frequently filtered search fields
CREATE INDEX IF NOT EXISTS idx_inventory_status ON inventory(status);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_sales_history_date ON sales_history(sale_date);

-- Composite covering index to optimize sales revenue aggregations by date range
CREATE INDEX IF NOT EXISTS idx_sales_history_composite ON sales_history(sale_date, product_id, quantity, sale_price);
