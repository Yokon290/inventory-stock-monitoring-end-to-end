-- =====================================================
-- Project: Inventory and Stock Monitoring
-- File: 04_inventory_metrics.sql
-- Goal: Create inventory business metrics
-- =====================================================


DROP TABLE IF EXISTS analytics.inventory_metrics;


CREATE TABLE analytics.inventory_metrics AS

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


-- 1) Inventory value at cost
ROUND(current_stock * unit_cost, 2) AS inventory_value_cost,


-- 2) Inventory value at selling price
ROUND(current_stock * unit_price, 2) AS inventory_value_price,


-- 3) Expected sales value over last 30 days
ROUND(qty_sold_last_30_days * unit_price, 2) AS expected_30d_sales_value,


-- 4) Gross margin per unit
ROUND(unit_price - unit_cost, 2) AS gross_margin_per_unit,

-- 5) Stock gap vs reorder level
(current_stock - reorder_level) AS stock_gap,


-- 6) Units to reorder
GREATEST(reorder_level - current_stock, 0) AS total_units_to_reorder,


-- 7) Estimated reorder cost
ROUND(
    GREATEST(reorder_level - current_stock, 0) * unit_cost, 2
) AS reorder_cost,


-- 7) Reorder flag
CASE
    WHEN current_stock IS NULL OR reorder_level IS NULL THEN 'Review'
    WHEN current_stock <= reorder_level THEN 'Reorder Needed'
    ELSE 'Sufficient Stock'
END AS reorder_flag,


-- 8) Stock to sales ratio
ROUND (
    current_stock::NUMERIC / NULLIF(qty_sold_last_30_days, 0), 2
) AS stock_to_sales_ratio,


-- 9) Days of cover
ROUND (
    current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0), 1
) AS days_of_cover,


-- 10) Stock risk level
CASE
    WHEN current_stock IS NULL OR reorder_level IS NULL OR qty_sold_last_30_days IS NULL THEN 'Review'
    WHEN current_stock = 0 THEN 'Critical'
    WHEN current_stock <= reorder_level THEN 'High'
    WHEN qty_sold_last_30_days > 0 
         AND (current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0)) <= 7 THEN 'High'
    WHEN qty_sold_last_30_days > 0
         AND (current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0)) <= 14 THEN 'Medium'
    ELSE 'Low'
END AS stock_risk_level,


-- 11) Overstock flag
 CASE
     WHEN current_stock IS NULL OR qty_sold_last_30_days IS NULL THEN 'Review'
     WHEN qty_sold_last_30_days = 0 AND current_stock > 0 THEN 'Dead Stock'
     WHEN qty_sold_last_30_days > 0
        AND (current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0)) > 180 THEN 'High Overstock'
     WHEN qty_sold_last_30_days > 0
        AND (current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0)) > 90 THEN 'Medium Overstock'
     WHEN qty_sold_last_30_days > 0
        AND (current_stock::NUMERIC / NULLIF(qty_sold_last_30_days / 30.0, 0)) > 45 THEN 'Low Overstock'
     ELSE 'Normal'
END AS overstock_flag,


-- 12) Lead time risk
CASE
    WHEN lead_time_days IS NULL THEN 'Review'
    WHEN lead_time_days >= 15 THEN 'High Lead Time'
    WHEN lead_time_days >= 8 THEN 'Medium Lead Time'
    ELSE 'Low Lead Time'
END AS lead_time_risk,


-- 13) Status consistency check
CASE
    WHEN inventory_status = 'In Stock' AND current_stock = 0 THEN 'Mismatch'
    WHEN inventory_status = 'Out of Stock' AND current_stock > 0 THEN 'Mismatch'
    WHEN inventory_status = 'Low Stock' AND current_stock > reorder_level THEN 'Check'
ELSE 'Ok'
END AS stock_status_match_flag,


-- 14) Receiving activity flag
CASE
    WHEN qty_received_last_30_days IS NULL THEN 'Review'
    WHEN qty_received_last_30_days = 0 THEN 'No Recent Receipt'
    ELSE 'Recent Receipt'
END AS receipt_activity_flag,

-- 15) Selling activity flag
CASE
    WHEN qty_sold_last_30_days IS NULL THEN 'Review'
    WHEN qty_sold_last_30_days = 0 THEN 'No Recent Sales'
    ELSE 'Recent Sales'
END AS sales_activity_flag


FROM clean.inventory_stock;
