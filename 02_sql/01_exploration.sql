-- ============================================
-- Project: Inventory & Stock Monitoring
-- File: 01_exploration.sql
-- Goal: Explore raw messy inventory data
-- Author: Yorman Gomez
-- ============================================


-- 1) Preview raw data
SELECT *
FROM raw.inventory_stock_stg
LIMIT 20;


-- 2) Count total rows
SELECT COUNT(*) AS total_rows
FROM raw.inventory_stock_stg;


-- 3) Check for duplicate record_id values
SELECT
  record_id,
  COUNT(*) AS duplicate_count
FROM raw.inventory_stock_stg
GROUP BY record_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC, record_id;


-- 4) Check missing / blank values by column
SELECT
  SUM(CASE WHEN record_id IS NULL OR BTRIM(record_id) = '' THEN 1 ELSE 0 END) AS missing_record_id,
  SUM(CASE WHEN product_id IS NULL OR BTRIM(product_id) = '' THEN 1 ELSE 0 END) AS missing_product_id,
  SUM(CASE WHEN product_name IS NULL OR BTRIM(product_name) = '' THEN 1 ELSE 0 END) AS missing_product_name,
  SUM(CASE WHEN category IS NULL OR BTRIM(category) = '' THEN 1 ELSE 0 END) AS missing_category,
  SUM(CASE WHEN sub_category IS NULL OR BTRIM(sub_category) = '' THEN 1 ELSE 0 END) AS missing_sub_category,
  SUM(CASE WHEN warehouse IS NULL OR BTRIM(warehouse) = '' THEN 1 ELSE 0 END) AS missing_warehouse,
  SUM(CASE WHEN supplier_name IS NULL OR BTRIM(supplier_name) = '' THEN 1 ELSE 0 END) AS missing_supplier_name,
  SUM(CASE WHEN current_stock IS NULL OR BTRIM(current_stock) = '' THEN 1 ELSE 0 END) AS missing_current_stock,
  SUM(CASE WHEN reorder_level IS NULL OR BTRIM(reorder_level) = '' THEN 1 ELSE 0 END) AS missing_reorder_level,
  SUM(CASE WHEN unit_cost IS NULL OR BTRIM(unit_cost) = '' THEN 1 ELSE 0 END) AS missing_unit_cost,
  SUM(CASE WHEN unit_price IS NULL OR BTRIM(unit_price) = '' THEN 1 ELSE 0 END) AS missing_unit_price,
  SUM(CASE WHEN qty_sold_last_30_days IS NULL OR BTRIM(qty_sold_last_30_days) = '' THEN 1 ELSE 0 END) AS missing_qty_sold_last_30_days,
  SUM(CASE WHEN qty_received_last_30_days IS NULL OR BTRIM(qty_received_last_30_days) = '' THEN 1 ELSE 0 END) AS missing_qty_received_last_30_days,
  SUM(CASE WHEN inventory_status IS NULL OR BTRIM(inventory_status) = '' THEN 1 ELSE 0 END) AS missing_inventory_status,
  SUM(CASE WHEN lead_time_days IS NULL OR BTRIM(lead_time_days) = '' THEN 1 ELSE 0 END) AS missing_lead_time_days,
  SUM(CASE WHEN last_received_date IS NULL OR BTRIM(last_received_date) = '' THEN 1 ELSE 0 END) AS missing_last_received_date,
  SUM(CASE WHEN last_sold_date IS NULL OR BTRIM(last_sold_date) = '' THEN 1 ELSE 0 END) AS missing_last_sold_date
FROM raw.inventory_stock_stg;


-- 5) Inspect distinct category values
SELECT
  DISTINCT category
FROM raw.inventory_stock_stg
ORDER BY category;


-- 6) Inspect distinct sub_category values
SELECT
  DISTINCT sub_category
FROM raw.inventory_stock_stg
GROUP BY sub_category;


-- 7) Inspect distinct warehouse values
SELECT
  DISTINCT warehouse
FROM raw.inventory_stock_stg
GROUP BY warehouse;


-- 8) Inspect distinct supplier values
SELECT
  DISTINCT supplier_name
FROM raw.inventory_stock_stg
GROUP BY supplier_name;


-- 9) Inspect distinct inventory_status values
SELECT
  inventory_status
FROM raw.inventory_stock_stg
GROUP BY inventory_status;


-- 10) Look for spaces / formatting issues in text columns
SELECT
  product_name,
  category,
  sub_category,
  warehouse,
  supplier_name,
  inventory_status
FROM raw.inventory_stock_stg
WHERE
  product_name <> BTRIM(product_name)
  OR category <> BTRIM(category)
  OR sub_category <> BTRIM(sub_category)
  OR warehouse <> BTRIM(warehouse)
  OR supplier_name <> BTRIM(supplier_name)
  OR inventory_status <> BTRIM(inventory_status)
LIMIT 50;


-- 11) Inspect current_stock values
SELECT
  current_stock
FROM raw.inventory_stock_stg
GROUP BY current_stock;


-- 12 Inspect reorder_level values
SELECT
  reorder_level
FROM raw.inventory_stock_stg
GROUP BY reorder_level;


-- 13) Inspect unit_cost values
SELECT
  unit_cost
FROM raw.inventory_stock_stg
GROUP BY unit_cost;


-- 14) Inspect unit_price values
SELECT
  unit_price
FROM raw.inventory_stock_stg
GROUP BY unit_price;


-- 15 Inspect qty_sold_last_30_days values
SELECT
  qty_sold_last_30_days
FROM raw.inventory_stock_stg
GROUP BY qty_sold_last_30_days;


-- 16) Inspect qty_received_last_30_days values
SELECT 
  qty_received_last_30_days
FROM raw.inventory_stock_stg
GROUP BY qty_received_last_30_days;


-- 17) Inspect lead_time_days values
SELECT
  lead_time_days
FROM raw.inventory_stock_stg
GROUP BY lead_time_days;


-- 18) Check values that are not clean integers in numeric-like columns
SELECT *
FROM raw.inventory_stock_stg
WHERE
  current_stock !~ '^\s*\d+\s*$'
  OR reorder_level !~ '^\s*\d+\s*$'
  OR qty_sold_last_30_days !~ '^\s*\d+\s*$'
  OR qty_received_last_30_days !~ '^\s*\d+\s*$'
  OR lead_time_days !~ '^\s*\d+\s*$'
LIMIT 50;


-- 19) Check values that are not clean decimal numbers in price columns
SELECT *
FROM raw.inventory_stock_stg
WHERE
  unit_cost !~ '^\s*\$?\d+(\.\d{1,2})?\s*$'
  OR unit_price !~ '^\s*\$?\d+(\.\d{1,2})?\s*$'
LIMIT 50;


-- 20) Inspect date columns
SELECT
  last_received_date,
  last_sold_date
FROM raw.inventory_stock_stg
LIMIT 50;


-- 21) Check distinct date values for pattern review
SELECT
  DISTINCT last_received_date
FROM raw.inventory_stock_stg
ORDER BY last_received_date;


SELECT
  DISTINCT last_sold_date
FROM raw.inventory_stock_stg
ORDER BY last_sold_date;


-- 22) Full-row duplicate check
SELECT
  record_id,
  product_id,
  product_name,
  category,
  sub_category,
  warehouse,
  supplier_name,
  current_stock,
  reorder_level,
  unit_cost,
  unit_price,
  qty_sold_last_30_days,
  qty_received_last_30_days,
  inventory_status,
  lead_time_days,
  last_received_date,
  last_sold_date,
  COUNT(*) AS row_count
FROM raw.inventory_stock_stg
GROUP BY
  record_id,
  product_id,
  product_name,
  category,
  sub_category,
  warehouse,
  supplier_name,
  current_stock,
  reorder_level,
  unit_cost,
  unit_price,
  qty_sold_last_30_days,
  qty_received_last_30_days,
  inventory_status,
  lead_time_days,
  last_received_date,
  last_sold_date
HAVING COUNT(*) > 1
ORDER BY row_count DESC, record_id;


-- 23) Quick business preview
-- products at potential stock risk based on raw values
SELECT
  product_name,
  warehouse,
  current_stock,
  reorder_level,
  inventory_status
FROM raw.inventory_stock_stg
LIMIT 20;

