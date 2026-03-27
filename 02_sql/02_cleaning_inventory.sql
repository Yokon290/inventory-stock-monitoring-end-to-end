-- =====================================================
-- Project: Inventory and Stock Monitoring
-- File: 02_cleaning_inventory.sql
-- Goal: Clean messy raw inventory data
-- =====================================================


DROP TABLE IF EXISTS clean.inventory_stock;


-- =====================================================
-- 1) Create clean table
-- =====================================================

CREATE TABLE clean.inventory_stock AS 

WITH base AS(

   SELECT
       *,

       -- detect duplicate rows
       ROW_NUMBER() OVER (
          PARTITION BY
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
        ORDER BY record_id
       ) AS rn
    FROM raw.inventory_stock_stg

),


-- =====================================================
-- 2) Remove exact duplicate rows
-- =====================================================


deduplicated AS (

    SELECT *
    FROM base
    WHERE rn = 1

),

-- =====================================================
-- 3) Apply data cleaing rules
-- =====================================================

cleaned AS (

    SELECT

      -- record_id
      CASE
          WHEN record_id IS NULL OR BTRIM(record_id) = '' THEN NULL
          WHEN BTRIM(record_id) ~ '^\d+$' THEN BTRIM(record_id)::INTEGER
          ELSE NULL
      END AS record_id,


      -- product_id
      CASE
          WHEN product_id IS NULL OR BTRIM(product_id) = '' THEN NULL
          ELSE UPPER(
            REPLACE(
                REGEXP_REPLACE(BTRIM(product_id), '\s+', ' ', 'g'),
                ' ',
                '-'
            )
          )
      END AS product_id,


      -- product_name
      CASE
          WHEN product_name IS NULL OR BTRIM(product_name) = '' THEN NULL
          WHEN LOWER(REGEXP_REPLACE(BTRIM(product_name), '\s+', ' ', 'g')) = 'laptop pro 15' THEN 'Laptop Pro 15'
          WHEN LOWER(REGEXP_REPLACE(BTRIM(product_name), '\s+', ' ', 'g')) = 'led monitor 24' THEN 'LED Monitor 24'
          WHEN LOWER(REGEXP_REPLACE(BTRIM(product_name), '\s+', ' ', 'g')) = 'usb-c hub' THEN 'USB-C Hub'
          
          ELSE INITCAP(REGEXP_REPLACE(BTRIM(product_name), '\s+', ' ', 'g'))
      END AS product_name,


      -- category
      CASE
          WHEN category IS NULL OR BTRIM(category) = '' THEN 'Unknown'

          WHEN LOWER(REPLACE(BTRIM(category),' ','')) = 'officesupplies'
          THEN 'Office Supplies'

          ELSE INITCAP(LOWER(BTRIM(category)))
      END AS category,


      -- sub_category
      CASE
          WHEN sub_category IS NULL OR BTRIM(sub_category) = '' THEN 'Unknown'
          ELSE INITCAP(LOWER(BTRIM(sub_category)))
      END AS sub_category,

      
      -- warehouse
      CASE
          WHEN warehouse IS NULL OR BTRIM(warehouse) = '' THEN 'Unknown'
          WHEN UPPER(BTRIM(warehouse)) = 'NORTH HUB' THEN 'North Hub'
          WHEN UPPER(BTRIM(warehouse)) = 'SOUTH HUB' THEN 'South Hub'
          WHEN UPPER(BTRIM(warehouse)) = 'WH-A' THEN 'WH-A'
          WHEN UPPER(BTRIM(warehouse)) = 'WH-B' THEN 'WH-B'
          WHEN UPPER(BTRIM(warehouse)) = 'WH-C' THEN 'WH-C'
          ELSE INITCAP(BTRIM(warehouse))
      END AS warehouse,


      -- supplier_name
      CASE
          WHEN supplier_name IS NULL OR BTRIM(supplier_name) = '' THEN 'Unknown'
          ELSE INITCAP(LOWER(BTRIM(supplier_name)))
      END AS supplier_name,


      -- current_stock
      CASE
          WHEN current_stock IS NULL OR BTRIM(current_stock) = '' THEN NULL
          WHEN REGEXP_REPLACE(current_stock, '[^0-9\-]', '', 'g') ~ '^-?\d+$'
          THEN REGEXP_REPLACE(current_stock, '[^0-9\-]', '', 'g')::INTEGER
          ELSE NULL
      END AS current_stock,


      -- reorder_level
      CASE
          WHEN reorder_level IS NULL OR BTRIM(reorder_level) = '' THEN NULL
          WHEN REGEXP_REPLACE(reorder_level, '[^0-9\-]', '', 'g') ~ '^-?\d+$'
          THEN REGEXP_REPLACE(reorder_level, '[^0-9\-]', '', 'g')::INTEGER
          ELSE NULL
      END AS reorder_level,


      -- unit_cost
      CASE
          WHEN unit_cost IS NULL OR BTRIM(unit_cost) = '' THEN NULL
          WHEN REGEXP_REPLACE(unit_cost, '[^0-9\.\-]', '', 'g') ~ '^-?\d+(\.\d+)?$'
          THEN REGEXP_REPLACE(unit_cost, '[^0-9\.\-]', '', 'g')::NUMERIC(10, 2)
          ELSE NULL
      END AS unit_cost,


      -- unit_price
      CASE
          WHEN unit_price IS NULL OR BTRIM(unit_price) = '' THEN NULL
          WHEN REGEXP_REPLACE(unit_price, '[^0-9\.\-]', '', 'g') ~ '^-?\d+(\.\d+)?$'
          THEN REGEXP_REPLACE(unit_price, '[^0-9\.\-]', '', 'g')::NUMERIC(10, 2)
          ELSE NULL
      END AS unit_price,


      -- qty_sold_last_30_days
      CASE
          WHEN qty_sold_last_30_days IS NULL OR BTRIM(qty_sold_last_30_days) = '' THEN NULL
          WHEN REGEXP_REPLACE(qty_sold_last_30_days, '[^0-9\-]', '', 'g') ~ '^-?\d+$'
          THEN REGEXP_REPLACE(qty_sold_last_30_days, '[^0-9\-]', '', 'g')::INTEGER
          ELSE NULL
      END AS qty_sold_last_30_days,


      -- qty_received_last_30_days
      CASE
          WHEN qty_received_last_30_days IS NULL OR BTRIM(qty_received_last_30_days) = '' THEN NULL
          WHEN REGEXP_REPLACE(qty_received_last_30_days, '[^0-9\-]', '', 'g') ~ '^-?\d+$'
          THEN REGEXP_REPLACE(qty_received_last_30_days, '[^0-9\-]', '', 'g')::INTEGER
          ELSE NULL
      END AS qty_received_last_30_days,


      -- inventory_status standardization
      CASE
          WHEN inventory_status IS NULL OR BTRIM(inventory_status) = '' THEN 'Unknown'

          WHEN LOWER(REPLACE(BTRIM(inventory_status),'-',' ')) IN ('instock', 'in stock')
          THEN 'In Stock'

          WHEN LOWER(REPLACE(BTRIM(inventory_status),'-',' ')) IN ('low stock', 'lowstock')
          THEN 'Low Stock'

          WHEN LOWER(REPLACE(BTRIM(inventory_status),'-',' ')) IN ('out of stock', 'outofstock')
          THEN 'Out of Stock'

          WHEN LOWER(REPLACE(BTRIM(inventory_status),'-',' ')) IN ('back order', 'backorder')
          THEN 'Back Order'

          ELSE INITCAP(LOWER(BTRIM(inventory_status)))
      END AS inventory_status,


      -- lead_time_days
      CASE
          WHEN lead_time_days IS NULL OR BTRIM(lead_time_days) = '' THEN NULL
          WHEN REGEXP_REPLACE(lead_time_days, '[^0-9\-]', '', 'g') ~ '^-?\d+$'
          THEN REGEXP_REPLACE(lead_time_days, '[^0-9\-]', '', 'g')::INTEGER
          ELSE NULL
      END AS lead_time_days,


      -- last_received_date
      CASE
          WHEN last_received_date IS NULL OR BTRIM(last_received_date) = '' THEN NULL

          WHEN BTRIM(last_received_date)  ~ '^\d{4}-\d{2}-\d{2}$'
          THEN TO_DATE(last_received_date, 'YYYY-MM-DD')

          WHEN BTRIM(last_received_date) ~ '^\d{2}/\d{2}/\d{4}$'
          THEN TO_DATE(last_received_date, 'MM/DD/YYYY')

          WHEN BTRIM(last_received_date) ~ '^\d{2}-\d{2}-\d{4}$'
          THEN TO_DATE(last_received_date, 'DD-MM-YYYY')

          ELSE NULL
      END AS last_received_date,


      -- last_sold_date
      CASE
          WHEN last_sold_date IS NULL OR BTRIM(last_sold_date) = '' THEN NULL

          WHEN BTRIM(last_sold_date) ~ '^\d{4}-\d{2}-\d{2}$'
          THEN TO_DATE(last_sold_date, 'YYYY-MM-DD')

          WHEN BTRIM(last_sold_date) ~ '^\d{2}/\d{2}/\d{4}$'
          THEN TO_DATE(last_sold_date, 'MM/DD/YYYY')

          WHEN BTRIM(last_sold_date) ~ '^\d{2}-\d{2}-\d{4}$'
          THEN TO_DATE(last_sold_date, 'DD-MM-YYYY')

          ELSE NULL
      END AS last_sold_date
      
    FROM deduplicated
)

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
    last_sold_date
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY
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
               ORDER BY record_id
           ) AS final_rn
    FROM cleaned
) t
WHERE final_rn = 1;
