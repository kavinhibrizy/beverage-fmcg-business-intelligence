-- =====================================================
-- FILE: 02_data_profiling.sql
-- PURPOSE: Initial data exploration and profiling
-- =====================================================

-- 1. Total records
SELECT
    COUNT(*) AS total_records
FROM staging.raw_fmcg_sales;


-- 2. Date range
SELECT
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date
FROM staging.raw_fmcg_sales;


-- 3. Unique values in categorical columns
SELECT 'SKU' AS column_name,
       COUNT(DISTINCT sku) AS unique_values
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Brand', COUNT(DISTINCT brand)
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Segment', COUNT(DISTINCT segment)
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Category', COUNT(DISTINCT category)
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Channel', COUNT(DISTINCT channel)
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Region', COUNT(DISTINCT region)
FROM staging.raw_fmcg_sales

UNION ALL

SELECT 'Pack Type', COUNT(DISTINCT pack_type)
FROM staging.raw_fmcg_sales;


-- 4. Numeric statistics
SELECT
    MIN(price_unit) AS min_price,
    MAX(price_unit) AS max_price,
    ROUND(AVG(price_unit), 2) AS avg_price,

    MIN(units_sold) AS min_units_sold,
    MAX(units_sold) AS max_units_sold,
    ROUND(AVG(units_sold), 2) AS avg_units_sold,

    MIN(stock_available) AS min_stock,
    MAX(stock_available) AS max_stock,
    ROUND(AVG(stock_available), 2) AS avg_stock,

    MIN(delivered_qty) AS min_delivered,
    MAX(delivered_qty) AS max_delivered,
    ROUND(AVG(delivered_qty), 2) AS avg_delivered,

    MIN(delivery_days) AS min_delivery_days,
    MAX(delivery_days) AS max_delivery_days,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days

FROM staging.raw_fmcg_sales;


-- 5. Promotion distribution
SELECT
    promotion_flag,
    COUNT(*) AS total_records
FROM staging.raw_fmcg_sales
GROUP BY promotion_flag
ORDER BY promotion_flag;