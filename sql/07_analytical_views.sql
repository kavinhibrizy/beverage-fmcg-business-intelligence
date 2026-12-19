-- =====================================================
-- FILE: 07_analytical_views.sql
-- PURPOSE: Reporting and analytical views
-- =====================================================

CREATE SCHEMA IF NOT EXISTS reporting;


-- 1. MONTHLY SALES PERFORMANCE
-- Drop first so renaming total_transactions -> total_records succeeds on existing databases
DROP VIEW IF EXISTS reporting.vw_monthly_sales;

CREATE OR REPLACE VIEW reporting.vw_monthly_sales AS
SELECT
    d.year,
    d.month,

    TO_DATE(
        d.year || '-' || LPAD(d.month::TEXT, 2, '0') || '-01',
        'YYYY-MM-DD'
    ) AS month_date,

    SUM(f.units_sold) AS total_units_sold,
    SUM(f.sales_revenue) AS total_revenue,
    COUNT(*) AS total_records,
    AVG(f.price_unit) AS average_unit_price

FROM analytics.fact_sales f

JOIN analytics.dim_date d
    ON f.date_key = d.date_key

GROUP BY
    d.year,
    d.month

ORDER BY
    d.year,
    d.month;


-- 2. PRODUCT PERFORMANCE
CREATE OR REPLACE VIEW reporting.vw_product_performance AS
SELECT
    p.sku,
    p.brand,
    p.segment,
    p.category,

    SUM(f.units_sold) AS total_units_sold,
    SUM(f.sales_revenue) AS total_revenue,
    COUNT(*) AS total_records,
    AVG(f.price_unit) AS average_unit_price

FROM analytics.fact_sales f

JOIN analytics.dim_product p
    ON f.product_key = p.product_key

GROUP BY
    p.sku,
    p.brand,
    p.segment,
    p.category;


-- 3. REGIONAL AND CHANNEL PERFORMANCE
CREATE OR REPLACE VIEW reporting.vw_regional_channel_performance AS
SELECT
    r.region,
    c.channel,

    SUM(f.units_sold) AS total_units_sold,
    SUM(f.sales_revenue) AS total_revenue,
    COUNT(*) AS total_records,
    AVG(f.delivery_days) AS average_delivery_days

FROM analytics.fact_sales f

JOIN analytics.dim_region r
    ON f.region_key = r.region_key

JOIN analytics.dim_channel c
    ON f.channel_key = c.channel_key

GROUP BY
    r.region,
    c.channel;


-- 4. PROMOTION PERFORMANCE
CREATE OR REPLACE VIEW reporting.vw_promotion_performance AS
SELECT
    promotion_flag,

    CASE
        WHEN promotion_flag = 1
            THEN 'Promotion'
        ELSE 'No Promotion'
    END AS promotion_status,

    COUNT(*) AS total_records,
    SUM(units_sold) AS total_units_sold,
    SUM(sales_revenue) AS total_revenue,
    AVG(units_sold) AS average_units_sold,
    AVG(price_unit) AS average_unit_price

FROM analytics.fact_sales

GROUP BY
    promotion_flag;


-- 5. OPERATIONAL PERFORMANCE
CREATE OR REPLACE VIEW reporting.vw_operational_performance AS
SELECT
    d.year,
    d.month,
    r.region,

    AVG(f.stock_available) AS average_stock_available,
    SUM(f.delivered_qty) AS total_delivered_qty,
    SUM(f.units_sold) AS total_units_sold,
    AVG(f.delivery_days) AS average_delivery_days

FROM analytics.fact_sales f

JOIN analytics.dim_date d
    ON f.date_key = d.date_key

JOIN analytics.dim_region r
    ON f.region_key = r.region_key

GROUP BY
    d.year,
    d.month,
    r.region;