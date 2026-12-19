-- =====================================================
-- FILE: 05_data_modeling.sql
-- PURPOSE: Star schema dimension modeling
-- =====================================================

CREATE SCHEMA IF NOT EXISTS analytics;


-- WARNING:
-- Drop fact table first because it references dimensions.
-- This is intended for rebuilding the model from clean data.

DROP TABLE IF EXISTS analytics.fact_sales;

DROP TABLE IF EXISTS analytics.dim_date;
DROP TABLE IF EXISTS analytics.dim_product;
DROP TABLE IF EXISTS analytics.dim_channel;
DROP TABLE IF EXISTS analytics.dim_region;
DROP TABLE IF EXISTS analytics.dim_pack_type;


-- 1. DATE DIMENSION
CREATE TABLE analytics.dim_date AS
SELECT DISTINCT
    date AS full_date,
    EXTRACT(YEAR FROM date)::INT AS year,
    EXTRACT(QUARTER FROM date)::INT AS quarter,
    EXTRACT(MONTH FROM date)::INT AS month,
    TRIM(TO_CHAR(date, 'Month')) AS month_name,
    EXTRACT(WEEK FROM date)::INT AS week_number,
    EXTRACT(DOW FROM date)::INT AS day_of_week,
    TRIM(TO_CHAR(date, 'Day')) AS day_name
FROM transform.fmcg_sales_clean;


ALTER TABLE analytics.dim_date
ADD COLUMN date_key INTEGER;

UPDATE analytics.dim_date
SET date_key = TO_CHAR(full_date, 'YYYYMMDD')::INTEGER;

ALTER TABLE analytics.dim_date
ALTER COLUMN date_key SET NOT NULL;

ALTER TABLE analytics.dim_date
ADD CONSTRAINT pk_dim_date PRIMARY KEY (date_key);


-- 2. PRODUCT DIMENSION
CREATE TABLE analytics.dim_product AS
SELECT DISTINCT
    sku,
    brand,
    segment,
    category
FROM transform.fmcg_sales_clean;


ALTER TABLE analytics.dim_product
ADD COLUMN product_key BIGINT GENERATED ALWAYS AS IDENTITY;

ALTER TABLE analytics.dim_product
ADD CONSTRAINT pk_dim_product PRIMARY KEY (product_key);


-- 3. CHANNEL DIMENSION
CREATE TABLE analytics.dim_channel AS
SELECT DISTINCT
    channel
FROM transform.fmcg_sales_clean;


ALTER TABLE analytics.dim_channel
ADD COLUMN channel_key BIGINT GENERATED ALWAYS AS IDENTITY;

ALTER TABLE analytics.dim_channel
ADD CONSTRAINT pk_dim_channel PRIMARY KEY (channel_key);


-- 4. REGION DIMENSION
CREATE TABLE analytics.dim_region AS
SELECT DISTINCT
    region
FROM transform.fmcg_sales_clean;


ALTER TABLE analytics.dim_region
ADD COLUMN region_key BIGINT GENERATED ALWAYS AS IDENTITY;

ALTER TABLE analytics.dim_region
ADD CONSTRAINT pk_dim_region PRIMARY KEY (region_key);


-- 5. PACK TYPE DIMENSION
CREATE TABLE analytics.dim_pack_type AS
SELECT DISTINCT
    pack_type
FROM transform.fmcg_sales_clean;


ALTER TABLE analytics.dim_pack_type
ADD COLUMN pack_type_key BIGINT GENERATED ALWAYS AS IDENTITY;

ALTER TABLE analytics.dim_pack_type
ADD CONSTRAINT pk_dim_pack_type PRIMARY KEY (pack_type_key);


-- 6. Validate dimension record counts
SELECT 'dim_date' AS dimension, COUNT(*) AS total_records
FROM analytics.dim_date

UNION ALL

SELECT 'dim_product', COUNT(*)
FROM analytics.dim_product

UNION ALL

SELECT 'dim_channel', COUNT(*)
FROM analytics.dim_channel

UNION ALL

SELECT 'dim_region', COUNT(*)
FROM analytics.dim_region

UNION ALL

SELECT 'dim_pack_type', COUNT(*)
FROM analytics.dim_pack_type;

--- 7. unique constraints
ALTER TABLE analytics.dim_product
ADD CONSTRAINT uq_dim_product_sku UNIQUE (sku);

ALTER TABLE analytics.dim_channel
ADD CONSTRAINT uq_dim_channel UNIQUE (channel);

ALTER TABLE analytics.dim_region
ADD CONSTRAINT uq_dim_region UNIQUE (region);

ALTER TABLE analytics.dim_pack_type
ADD CONSTRAINT uq_dim_pack_type UNIQUE (pack_type);