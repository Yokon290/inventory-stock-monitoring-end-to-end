-- =====================================================
-- 04_validation_metrics.sql
-- Goal: Validate inventory metrics table
-- =====================================================


-- 1) Row count check
SELECT COUNT(*) AS total_rows
FROM analytics.inventory_metrics;


-- 2) Null check on key metrics
SELECT
  SUM(CASE WHEN inventory_value_cost IS NULL THEN 1 ELSE 0 END) AS null_inventory_value,
  SUM(CASE WHEN days_of_cover IS NULL THEN 1 ELSE 0 END) AS null_days_of_cover,
  SUM(CASE WHEN stock_risk_level IS NULL THEN 1 ELSE 0 END) AS null_stock_risk
FROM analytics.inventory_metrics;


-- 3) Risk distribution
SELECT
  stock_risk_level,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY stock_risk_level
ORDER BY product_count DESC;


-- 4) Reorder flag distribution
SELECT
  reorder_flag,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY reorder_flag
ORDER BY product_count DESC;


-- 5) Overstock distribution
SELECT
  overstock_flag,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY overstock_flag
ORDER BY product_count DESC;


-- 6) Check mismatches between status and stock
SELECT *
FROM analytics.inventory_metrics
WHERE stock_status_match_flag <> 'Ok'
LIMIT 20;


-- 7) Check negative or weird values
SELECT *
FROM analytics.inventory_metrics
WHERE current_stock < 0
    OR unit_price < 0
    OR unit_cost < 0;


-- 8) Check unrealistic price relationships
SELECT *
FROM analytics.inventory_metrics
WHERE unit_price < unit_cost;


-- 9) Check if many products have low sales
SELECT 
  COUNT(*) AS low_sales_products
FROM analytics.inventory_metrics
WHERE qty_sold_last_30_days <= 5;


-- 10) Check average stock levels
SELECT
  AVG(current_stock) AS avg_stock,
  PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY current_stock) AS p90_stock
FROM analytics.inventory_metrics;


-- 11) Check average sales
SELECT
  AVG(qty_sold_last_30_days) AS avg_sales_30d
FROM analytics.inventory_metrics;