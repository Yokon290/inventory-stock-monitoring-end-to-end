-- =====================================================================================
-- File: 05_inventory_analysis.sql
-- Goal: Analyze inventory risks, value, and stock opportunities
-- =====================================================================================


-- =====================================================================================
-- Section A) Ad hoc KPI queries / quick checks
-- Purpose: Fast validation and executive summary checks
-- =====================================================================================


-- A1) Inventory summary KPIs
SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT product_id) AS distinct_products,
  ROUND(SUM(inventory_value_cost), 2) AS total_inventory_cost,
  ROUND(SUM(inventory_value_price), 2) AS total_inventory_price,
  SUM(CASE WHEN reorder_flag = 'Reorder Needed' THEN 1 ELSE 0 END) AS reorder_needed_count,
  SUM(CASE WHEN stock_risk_level IN ('Critical', 'High') THEN 1 ELSE 0 END) AS high_risk_count,
  SUM(CASE WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock') THEN 1 ELSE 0 END) AS overstock_count,
  SUM(CASE WHEN overstock_flag = 'Dead Stock' THEN 1 ELSE 0 END) AS dead_stock_count
FROM analytics.inventory_metrics;


-- A2) Stock risk distribution
SELECT
  stock_risk_level,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY stock_risk_level
ORDER BY product_count DESC;


-- A3) Reorder flag distribution
SELECT
  reorder_flag,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY reorder_flag
ORDER BY product_count DESC;


-- A4) Overstock distribution
SELECT 
  overstock_flag,
  COUNT(*) AS product_count
FROM analytics.inventory_metrics
GROUP BY overstock_flag
ORDER BY product_count DESC;


-- A5) Stock risk distribution with percentages
SELECT
  stock_risk_level,
  COUNT(*) AS product_count,
  ROUND(100.00 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_products
FROM analytics.inventory_metrics
GROUP BY stock_risk_level
ORDER BY product_count DESC;


-- A6) Overstock distribution with percentages and values
SELECT
  overstock_flag,
  COUNT(*) AS product_count,
  ROUND(100.00 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_products,
  ROUND(SUM(inventory_value_cost), 2) AS inventory_value_cost
FROM analytics.inventory_metrics
GROUP BY overstock_flag
ORDER BY inventory_value_cost DESC NULLS LAST;


-- A7) Capital tied up in dead stock and overstock
SELECT
  CASE
      WHEN overstock_flag = 'Dead Stock' THEN 'Dead Stock'
      WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock') THEN 'Overstock'
      ELSE 'Other'
  END AS inventory_issue_group,
  COUNT(*) AS product_count,
  ROUND(SUM(inventory_value_cost), 2) AS inventory_value_cost
FROM analytics.inventory_metrics
GROUP BY
  CASE
      WHEN overstock_flag = 'Dead Stock' THEN 'Dead Stock'
      WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock') THEN 'Overstock'
      ELSE 'Other'
  END
ORDER BY inventory_value_cost DESC NULLS LAST;


-- A8) Priority action summary
SELECT
  SUM(CASE WHEN stock_risk_level IN ('Critical', 'High') THEN 1 ELSE 0 END) AS urgent_restock_items,
  SUM(CASE WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock') THEN 1 ELSE 0 END) AS overstock_items,
  SUM(CASE WHEN overstock_flag = 'Dead Stock' THEN 1 ELSE 0 END) AS dead_stock_items,
  ROUND(SUM(CASE WHEN stock_risk_level IN ('Critical', 'High') THEN inventory_value_cost ELSE 0 END), 2) AS urgent_restock_value_cost,
  ROUND(SUM(CASE WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock', 'Dead Stock') THEN inventory_value_cost ELSE 0 END), 2) AS excess_stock_value_cost
FROM analytics.inventory_metrics;


-- A9) Executive inventory imbalance summary
SELECT
    ROUND(
        100.0 * SUM(CASE WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock') THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS pct_overstock_items,
    ROUND(
        100.0 * SUM(CASE WHEN overstock_flag = 'Dead Stock' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS pct_dead_stock_items,
    ROUND(
        100.0 * SUM(CASE WHEN stock_risk_level IN ('Critical', 'High') THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS pct_urgent_restock_items,
    ROUND(
        SUM(CASE WHEN overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock', 'Dead Stock') THEN inventory_value_cost ELSE 0 END),
        2
    ) AS inventory_value_tied_up_in_problem_stock
FROM analytics.inventory_metrics;


-- =====================================================================================
-- Section B) Detailed analysis queries
-- Purpose: Deeper business analysis by warehouse, category, supplier, and item
-- =====================================================================================


-- B1) Reorder-needed items by warehouse
SELECT
  warehouse,
  COUNT(*) AS reorder_items,
  ROUND(SUM(inventory_value_cost), 2) AS reorder_inventory_value_cost
FROM analytics.inventory_metrics
WHERE reorder_flag = 'Reorder Needed'
GROUP BY warehouse
ORDER BY reorder_items DESC, reorder_inventory_value_cost DESC;


-- B2) Reorder-needed items by category
SELECT
  category,
  COUNT(*) AS reorder_items,
  ROUND(SUM(inventory_value_cost), 2) AS reorder_inventory_value_cost
FROM analytics.inventory_metrics
WHERE reorder_flag = 'Reorder Needed'
GROUP BY category
ORDER BY reorder_items DESC, reorder_inventory_value_cost DESC;


-- B3) Inventory value by category
SELECT
  category,
  COUNT(*) AS product_count,
  ROUND(SUM(inventory_value_cost), 2) AS inventory_value_cost,
  ROUND(SUM(inventory_value_price), 2) AS inventory_value_price
FROM analytics.inventory_metrics
GROUP BY category
ORDER BY inventory_value_cost DESC;


-- B4) Inventory value by warehouse
SELECT
  warehouse,
  COUNT(*) AS product_count,
  ROUND(SUM(inventory_value_cost), 2) AS inventory_value_cost,
  ROUND(SUM(inventory_value_price), 2) AS inventory_value_price
FROM analytics.inventory_metrics
GROUP BY warehouse
ORDER BY inventory_value_cost DESC;


-- B5) Supplier risk summary
SELECT
  supplier_name,
  COUNT(*) AS total_products,
  SUM(CASE WHEN stock_risk_level = 'Critical' THEN 1 ELSE 0 END) AS critical_items,
  SUM(CASE WHEN reorder_flag = 'Reorder Needed' THEN 1 ELSE 0 END) AS reorder_items,
  ROUND(SUM(inventory_value_cost), 2) AS inventory_value_cost
FROM analytics.inventory_metrics
GROUP BY supplier_name
ORDER BY critical_items DESC, reorder_items DESC, inventory_value_cost DESC;


-- B6) Top critical / high-risk items
SELECT
  record_id,
  product_id,
  product_name,
  category,
  warehouse,
  supplier_name,
  current_stock,
  reorder_level,
  qty_sold_last_30_days,
  days_of_cover,
  stock_risk_level,
  reorder_flag
FROM analytics.inventory_metrics
WHERE stock_risk_level IN ('Critical', 'High')
ORDER BY
  CASE stock_risk_level
    WHEN 'Critical' THEN 1
    WHEN 'High' THEN 2
    ELSE 3
  END,
  current_stock ASC;


-- B7) Dead stock items
SELECT
  record_id,
  product_id,
  product_name,
  category,
  warehouse,
  supplier_name,
  current_stock,
  qty_sold_last_30_days,
  inventory_value_cost,
  overstock_flag
FROM analytics.inventory_metrics
WHERE overstock_flag = 'Dead Stock'
ORDER BY inventory_value_cost DESC NULLS LAST;


-- B8) High overstock items
SELECT
  record_id,
  product_id,
  product_name,
  category,
  warehouse,
  supplier_name,
  current_stock,
  qty_sold_last_30_days,
  days_of_cover,
  inventory_value_cost,
  overstock_flag
FROM analytics.inventory_metrics
WHERE overstock_flag = 'High Overstock'
ORDER BY days_of_cover DESC NULLS LAST, inventory_value_cost DESC NULLS LAST;


-- B9) Status mismatches
SELECT
  record_id,
  product_id,
  product_name,
  warehouse,
  current_stock,
  reorder_level,
  inventory_status,
  stock_status_match_flag
FROM analytics.inventory_metrics
WHERE stock_status_match_flag <> 'Ok'
ORDER BY record_id;


-- B10) Review-needed records
SELECT
  record_id,
  product_id,
  product_name,
  category,
  warehouse,
  supplier_name,
  current_stock,
  reorder_level,
  unit_cost,
  unit_price,
  qty_sold_last_30_days,
  lead_time_days,
  stock_risk_level,
  reorder_flag,
  overstock_flag
FROM analytics.inventory_metrics
WHERE stock_risk_level = 'Review'
  OR reorder_flag = 'Review'
  OR overstock_flag = 'Review'
ORDER BY record_id;


-- B11) Low-sales / high-stock products
SELECT
  record_id,
  product_id,
  product_name,
  category,
  warehouse,
  supplier_name,
  current_stock,
  qty_sold_last_30_days,
  days_of_cover,
  inventory_value_cost,
  CASE
      WHEN qty_sold_last_30_days <= 5
       AND current_stock > (
           SELECT AVG(current_stock)
           FROM analytics.inventory_metrics
       )
       THEN 'Likely Overstock'
       ELSE 'Other'
  END AS stock_sales_signal
FROM analytics.inventory_metrics
WHERE qty_sold_last_30_days <= 5
  AND current_stock > (
      SELECT AVG(current_stock)
      FROM analytics.inventory_metrics
  )
ORDER BY days_of_cover DESC NULLS LAST, inventory_value_cost DESC NULLS LAST; 


-- B12) Overstock value by warehouse
SELECT
  warehouse,
  COUNT(*) AS overstock_products,
  ROUND(SUM(inventory_value_cost), 2) AS overstock_inventory_value_cost
FROM analytics.inventory_metrics
WHERE overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock', 'Dead Stock')
GROUP BY warehouse
ORDER BY overstock_inventory_value_cost DESC NULLS LAST;


-- B13) Overstock value by category
SELECT
  category,
  COUNT(*) AS overstock_products,
  ROUND(SUM(inventory_value_cost), 2) AS overstock_inventory_value_cost
FROM analytics.inventory_metrics
WHERE overstock_flag IN ('High Overstock', 'Medium Overstock', 'Low Overstock', 'Dead Stock')
GROUP BY category
ORDER BY overstock_inventory_value_cost DESC NULLS LAST;


-- B14) Reorder gap by category
SELECT
  category,
  COUNT(*) AS reorder_items,
  SUM(GREATEST(reorder_level - current_stock, 0)) AS total_units_to_reorder,
  ROUND(SUM(GREATEST(reorder_level - current_stock, 0) * unit_cost), 2) AS estimated_reorder_cost
FROM analytics.inventory_metrics
WHERE reorder_flag = 'Reorder Needed'
GROUP BY category
ORDER BY estimated_reorder_cost DESC NULLS LAST, total_units_to_reorder DESC NULLS LAST;


-- B15) Reorder gap by warehouse
SELECT
  warehouse,
  COUNT(*) AS reorder_items,
  SUM(GREATEST(reorder_level - current_stock, 0)) AS total_units_to_reorder,
  ROUND(SUM(GREATEST(reorder_level - current_stock, 0) * unit_cost), 2) AS estimated_reorder_cost
FROM analytics.inventory_metrics
WHERE reorder_flag = 'Reorder Needed'
GROUP BY warehouse
ORDER BY estimated_reorder_cost DESC NULLS LAST, total_units_to_reorder DESC NULLS LAST;


