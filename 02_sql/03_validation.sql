-- =====================================================
-- Project: Inventory and Stock Monitoring
-- File: 03_validation.sql
-- Goal: Validate cleaned inventory data
-- =====================================================


-- 1) Row count after cleaning
SELECT COUNT(*)
FROM clean.inventory_stock;


-- 2) Check duplicate record_id values
SELECT
  record_id,
  COUNT(*) AS duplicate_count
FROM clean.inventory_stock
GROUP BY record_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC, record_id;


-- 3) Inspect duplicate record_id rows
SELECT *
FROM clean.inventory_stock
WHERE record_id IN (
    SELECT record_id
    FROM clean.inventory_stock
    GROUP BY record_id
    HAVING COUNT(*) > 1
)
ORDER BY record_id;


-- 4) Check missing values by column
SELECT
  SUM(CASE WHEN record_id IS NULL THEN 1 ELSE 0 END) AS missing_record_id,
  SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS missing_product_id,
  SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS missing_product_name,
  SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS missing_category,
  SUM(CASE WHEN sub_category IS NULL THEN 1 ELSE 0 END) AS missing_sub_category,
  SUM(CASE WHEN warehouse IS NULL THEN 1 ELSE 0 END) AS missing_warehouse,
  SUM(CASE WHEN supplier_name IS NULL THEN 1 ELSE 0 END) AS missing_supplier_name,
  SUM(CASE WHEN current_stock IS NULL THEN 1 ELSE 0 END) AS missing_current_stock,
  SUM(CASE WHEN reorder_level IS NULL THEN 1 ELSE 0 END) AS missing_reorder_level,
  SUM(CASE WHEN unit_cost IS NULL THEN 1 ELSE 0 END) AS missing_unit_cost,
  SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS missing_unit_price,
  SUM(CASE WHEN qty_sold_last_30_days IS NULL THEN 1 ELSE 0 END) AS missing_qty_sold_last_30_days,
  SUM(CASE WHEN qty_received_last_30_days IS NULL THEN 1 ELSE 0 END) AS missing_qty_received_last_30_days,
  SUM(CASE WHEN inventory_status IS NULL THEN 1 ELSE 0 END) AS missing_inventory_status,
  SUM(CASE WHEN lead_time_days IS NULL THEN 1 ELSE 0 END) AS missing_lead_time_days,
  SUM(CASE WHEN last_received_date IS NULL THEN 1 ELSE 0 END) AS missing_last_received_date,
  SUM(CASE WHEN last_sold_date IS NULL THEN 1 ELSE 0 END) AS missing_last_sold_date
  FROM clean.inventory_stock;


-- 5) Check data types 
SELECT
  column_name,
  data_type
FROM information_schema.columns
WHERE table_schema = 'clean'
  AND table_name = 'inventory_stock'
ORDER BY ordinal_position;


-- 6) Check standardized category values
SELECT DISTINCT category
FROM clean.inventory_stock
ORDER BY category;


-- 7) Check standardized warehouse values
SELECT DISTINCT warehouse
FROM clean.inventory_stock
ORDER BY warehouse;


-- 8) Check standardize inventory_status values
SELECT DISTINCT inventory_status
FROM clean.inventory_stock
ORDER BY inventory_status;


-- 9) Check for negative values
SELECT *
FROM clean.inventory_stock
WHERE current_stock < 0
   OR reorder_level < 0
   OR unit_cost < 0
   OR unit_price < 0
   OR qty_sold_last_30_days < 0
   OR qty_received_last_30_days < 0
   OR lead_time_days < 0;


-- 10) Check for impossible price relationships
SELECT *
FROM clean.inventory_stock
WHERE unit_price < unit_cost;


-- 11) Check business logic: stock below reorder level
SELECT *
FROM clean.inventory_stock
WHERE current_stock < reorder_level
ORDER BY current_stock, reorder_level;


-- 12) Preview the final clean data
SELECT *
FROM clean.inventory_stock
LIMIT 20;

