-- =====================================================
-- FILE: 04_data_cleaning.sql
-- PURPOSE: Data cleaning and quarantine management
-- =====================================================

CREATE SCHEMA IF NOT EXISTS transform;


-- WARNING:
-- The following commands replace existing output tables.
-- Raw data in staging is not affected.

DROP TABLE IF EXISTS transform.fmcg_sales_clean;
DROP TABLE IF EXISTS transform.fmcg_sales_quarantine;


-- 1. Create quarantine table
CREATE TABLE transform.fmcg_sales_quarantine AS
SELECT
    *,
    CONCAT_WS(
        '; ',
        CASE
            WHEN units_sold < 0
            THEN 'Negative units_sold'
        END,
        CASE
            WHEN stock_available < 0
            THEN 'Negative stock_available'
        END,
        CASE
            WHEN delivered_qty < 0
            THEN 'Negative delivered_qty'
        END
    ) AS quarantine_reason

FROM staging.raw_fmcg_sales

WHERE
    units_sold < 0
    OR stock_available < 0
    OR delivered_qty < 0;


-- 2. Create clean table
CREATE TABLE transform.fmcg_sales_clean AS
SELECT *
FROM staging.raw_fmcg_sales
WHERE
    COALESCE(units_sold, 0) >= 0
    AND COALESCE(stock_available, 0) >= 0
    AND COALESCE(delivered_qty, 0) >= 0;


-- 3. Validate cleaning results
SELECT
    'raw' AS data_layer,
    COUNT(*) AS total_records
FROM staging.raw_fmcg_sales

UNION ALL

SELECT
    'clean',
    COUNT(*)
FROM transform.fmcg_sales_clean

UNION ALL

SELECT
    'quarantine',
    COUNT(*)
FROM transform.fmcg_sales_quarantine;


-- 4. Verify no negative values remain in clean table
SELECT
    COUNT(*) AS remaining_negative_records
FROM transform.fmcg_sales_clean
WHERE units_sold < 0
   OR stock_available < 0
   OR delivered_qty < 0;