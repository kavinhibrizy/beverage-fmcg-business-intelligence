-- =====================================================
-- PROJECT: FMCG BUSINESS INTELLIGENCE
-- FILE: 01_database_setup.sql
-- PURPOSE: Database and schema setup
-- =====================================================

-- Create schemas
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS transform;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS reporting;


-- Create raw FMCG sales table
CREATE TABLE IF NOT EXISTS staging.raw_fmcg_sales (
    date DATE,
    sku VARCHAR(20),
    brand VARCHAR(50),
    segment VARCHAR(50),
    category VARCHAR(50),
    channel VARCHAR(30),
    region VARCHAR(30),
    pack_type VARCHAR(30),
    price_unit NUMERIC(10,2),
    promotion_flag SMALLINT,
    delivery_days SMALLINT,
    stock_available INTEGER,
    delivered_qty INTEGER,
    units_sold INTEGER
);

-- =====================================================
-- CSV IMPORT
-- Import FMCG_2022_2024.csv into:
-- staging.raw_fmcg_sales
--
-- Use pgAdmin Import/Export:
-- Format: CSV
-- Header: ON
-- Delimiter: ,
-- =====================================================