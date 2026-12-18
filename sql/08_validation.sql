-- =====================================================
-- FILE: 08_validation.sql
-- PURPOSE: Final database validation
-- =====================================================


-- 1. CHECK TABLE INVENTORY
SELECT
    table_schema,
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema IN (
    'staging',
    'transform',
    'analytics',
    'reporting'
)
ORDER BY
    table_schema,
    table_name;


-- 2. CHECK PRIMARY KEYS
SELECT
    tc.table_name,
    kcu.column_name,
    tc.constraint_type
FROM information_schema.table_constraints tc

JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema

WHERE tc.table_schema = 'analytics'
  AND tc.constraint_type = 'PRIMARY KEY'

ORDER BY tc.table_name;


-- 3. CHECK FOREIGN KEYS
SELECT
    tc.table_name,
    tc.constraint_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column

FROM information_schema.table_constraints tc

JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema

JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
    AND ccu.table_schema = tc.table_schema

WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'analytics'

ORDER BY tc.table_name;


-- 4. CHECK FACT TABLE GRAIN
SELECT
    COUNT(*) AS total_rows,

    COUNT(DISTINCT (
        date_key,
        product_key,
        channel_key,
        region_key,
        pack_type_key
    )) AS unique_combinations

FROM analytics.fact_sales;


-- 5. CHECK REPORTING VIEWS
SELECT
    'monthly_sales' AS view_name,
    COUNT(*) AS records
FROM reporting.vw_monthly_sales

UNION ALL

SELECT
    'product_performance',
    COUNT(*)
FROM reporting.vw_product_performance

UNION ALL

SELECT
    'regional_channel_performance',
    COUNT(*)
FROM reporting.vw_regional_channel_performance

UNION ALL

SELECT
    'promotion_performance',
    COUNT(*)
FROM reporting.vw_promotion_performance

UNION ALL

SELECT
    'operational_performance',
    COUNT(*)
FROM reporting.vw_operational_performance;


-- 6. CHECK OVERALL SALES KPI
SELECT
    COUNT(*) AS total_records,
    SUM(units_sold) AS total_units_sold,
    ROUND(SUM(sales_revenue), 2) AS total_revenue,
    ROUND(AVG(price_unit), 2) AS average_unit_price,
    ROUND(AVG(delivery_days), 2) AS average_delivery_days

FROM analytics.fact_sales;


-- 7. CHECK MONTHLY SALES
SELECT *
FROM reporting.vw_monthly_sales
ORDER BY month_date;


-- 8. CHECK PRODUCT PERFORMANCE
SELECT *
FROM reporting.vw_product_performance
ORDER BY total_revenue DESC;


-- 9. CHECK REGIONAL AND CHANNEL PERFORMANCE
SELECT *
FROM reporting.vw_regional_channel_performance
ORDER BY total_revenue DESC;


-- 10. CHECK PROMOTION PERFORMANCE
SELECT *
FROM reporting.vw_promotion_performance;


-- 11. CHECK OPERATIONAL PERFORMANCE
SELECT *
FROM reporting.vw_operational_performance
ORDER BY year, month, region;