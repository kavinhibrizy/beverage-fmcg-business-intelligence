-- =====================================================
-- FILE: 06_fact_sales.sql
-- PURPOSE: Fact table creation and relationship setup
-- =====================================================

-- 1. Create fact table
CREATE TABLE analytics.fact_sales AS
SELECT
    d.date_key,
    p.product_key,
    c.channel_key,
    r.region_key,
    pt.pack_type_key,

    s.price_unit,
    s.promotion_flag,
    s.delivery_days,
    s.stock_available,
    s.delivered_qty,
    s.units_sold,

    (s.price_unit * s.units_sold) AS sales_revenue

FROM transform.fmcg_sales_clean s

JOIN analytics.dim_date d
    ON s.date = d.full_date

JOIN analytics.dim_product p
    ON s.sku = p.sku

JOIN analytics.dim_channel c
    ON s.channel = c.channel

JOIN analytics.dim_region r
    ON s.region = r.region

JOIN analytics.dim_pack_type pt
    ON s.pack_type = pt.pack_type;


-- 2. Add surrogate primary key
ALTER TABLE analytics.fact_sales
ADD COLUMN sales_key BIGINT GENERATED ALWAYS AS IDENTITY;

ALTER TABLE analytics.fact_sales
ADD CONSTRAINT pk_fact_sales
PRIMARY KEY (sales_key);


-- 3. Add foreign keys
ALTER TABLE analytics.fact_sales
ADD CONSTRAINT fk_sales_date
FOREIGN KEY (date_key)
REFERENCES analytics.dim_date(date_key);


ALTER TABLE analytics.fact_sales
ADD CONSTRAINT fk_sales_product
FOREIGN KEY (product_key)
REFERENCES analytics.dim_product(product_key);


ALTER TABLE analytics.fact_sales
ADD CONSTRAINT fk_sales_channel
FOREIGN KEY (channel_key)
REFERENCES analytics.dim_channel(channel_key);


ALTER TABLE analytics.fact_sales
ADD CONSTRAINT fk_sales_region
FOREIGN KEY (region_key)
REFERENCES analytics.dim_region(region_key);


ALTER TABLE analytics.fact_sales
ADD CONSTRAINT fk_sales_pack_type
FOREIGN KEY (pack_type_key)
REFERENCES analytics.dim_pack_type(pack_type_key);


-- 4. Add unique grain constraint
ALTER TABLE analytics.fact_sales
ADD CONSTRAINT uq_fact_sales_grain
UNIQUE (
    date_key,
    product_key,
    channel_key,
    region_key,
    pack_type_key
);


-- 5. Validate fact table
SELECT
    COUNT(*) AS total_records,
    SUM(units_sold) AS total_units_sold,
    ROUND(SUM(sales_revenue), 2) AS total_sales_revenue,
    ROUND(AVG(price_unit), 2) AS average_unit_price
FROM analytics.fact_sales;