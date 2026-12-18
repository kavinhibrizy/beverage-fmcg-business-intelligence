-- =====================================================
-- FILE: 03_data_quality_checks.sql
-- PURPOSE: Data quality assessment
-- =====================================================

-- 1. Check missing values
SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE date IS NULL
    ) AS null_date,

    COUNT(*) FILTER (
        WHERE sku IS NULL OR TRIM(sku) = ''
    ) AS null_sku,

    COUNT(*) FILTER (
        WHERE price_unit IS NULL
    ) AS null_price,

    COUNT(*) FILTER (
        WHERE units_sold IS NULL
    ) AS null_units_sold,

    COUNT(*) FILTER (
        WHERE stock_available IS NULL
    ) AS null_stock,

    COUNT(*) FILTER (
        WHERE delivered_qty IS NULL
    ) AS null_delivered_qty

FROM staging.raw_fmcg_sales;


-- 2. Check negative values
SELECT
    COUNT(*) FILTER (
        WHERE units_sold < 0
    ) AS negative_units_sold,

    COUNT(*) FILTER (
        WHERE stock_available < 0
    ) AS negative_stock,

    COUNT(*) FILTER (
        WHERE delivered_qty < 0
    ) AS negative_delivered_qty

FROM staging.raw_fmcg_sales;


-- 3. Display records with negative values
SELECT *
FROM staging.raw_fmcg_sales
WHERE units_sold < 0
   OR stock_available < 0
   OR delivered_qty < 0
ORDER BY date;


-- 4. Check duplicate business grain
SELECT
    date,
    sku,
    channel,
    region,
    pack_type,
    COUNT(*) AS duplicate_count
FROM staging.raw_fmcg_sales
GROUP BY
    date,
    sku,
    channel,
    region,
    pack_type
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- 5. Check SKU attribute consistency
SELECT
    sku,
    COUNT(DISTINCT brand) AS brand_count,
    COUNT(DISTINCT segment) AS segment_count,
    COUNT(DISTINCT category) AS category_count,
    COUNT(DISTINCT pack_type) AS pack_type_count
FROM staging.raw_fmcg_sales
GROUP BY sku
HAVING
    COUNT(DISTINCT brand) > 1
    OR COUNT(DISTINCT segment) > 1
    OR COUNT(DISTINCT category) > 1
    OR COUNT(DISTINCT pack_type) > 1
ORDER BY sku;


-- 6. Check promotion flag values
SELECT
    promotion_flag,
    COUNT(*) AS total_records
FROM staging.raw_fmcg_sales
GROUP BY promotion_flag
ORDER BY promotion_flag;


-- 7. Check invalid prices
SELECT *
FROM staging.raw_fmcg_sales
WHERE price_unit IS NULL
   OR price_unit <= 0;