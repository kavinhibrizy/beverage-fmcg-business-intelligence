# Data Dictionary — FMCG Business Intelligence (`fmcg_business_intelligence`)

This dictionary documents the **implemented PostgreSQL schema** across `staging`, `transform`, `analytics`, and `reporting` (`sql/01_database_setup.sql` through `sql/08_validation.sql`), distinguishing **source columns**, **transformed columns**, and **derived analytical metrics**.

---

## 1. Staging Layer (`staging.raw_fmcg_sales`)

- **Script:** `sql/01_database_setup.sql`
- **Source file:** `data/raw/FMCG_2022_2024.csv` (`190,757` records, `14` columns)
- **Validated unique business grain (`sql/03_data_quality_checks.sql`):** `(date, sku, channel, region, pack_type)` (`0` duplicates). Note: `(date, sku, channel, region)` is also unique in the source CSV.

### Source Columns

| Column | PostgreSQL Type | Category | Description | Observed Values / Range |
|---|---|---|---|---|
| `date` | `DATE` | Source | Observation calendar date (`YYYY-MM-DD`). | `2022-01-21` to `2024-12-31` (1,076 distinct dates) |
| `sku` | `VARCHAR(20)` | Source | Stock Keeping Unit identifier. Maps 1:1 to `(brand, segment, category)`. | 30 distinct SKUs (`JU-021` to `YO-029`) |
| `brand` | `VARCHAR(50)` | Source | Product brand name. Each brand belongs to 1 category (8 span multiple segments). | 14 distinct brands |
| `segment` | `VARCHAR(50)` | Source | Product sub-category segment (`<Category>-Seg1/2/3`). | 13 distinct segments |
| `category` | `VARCHAR(50)` | Source | Top-level product category. | 5 values: `Juice`, `Milk`, `ReadyMeal`, `SnackBar`, `Yogurt` |
| `channel` | `VARCHAR(30)` | Source | Sales distribution channel. | 3 values: `Discount`, `E-commerce`, `Retail` |
| `region` | `VARCHAR(30)` | Source | Geographic sales region. | 3 values: `PL-Central`, `PL-North`, `PL-South` |
| `pack_type` | `VARCHAR(30)` | Source | Packaging format for the observation. Each SKU appears across all 3 pack types. | 3 values: `Carton`, `Multipack`, `Single` |
| `price_unit` | `NUMERIC(10, 2)` | Source | Unit price per item (assumed selling price per unit). | `1.50` to `9.00` (751 distinct values; 0 `<= 0`) |
| `promotion_flag` | `SMALLINT` | Source | Promotional indicator (`1` = Promotion, `0` = No Promotion). | `0` (162,296 rows), `1` (28,461 rows) |
| `delivery_days` | `SMALLINT` | Source | Delivery lead time in days. | `1` to `5` |
| `stock_available` | `INTEGER` | Source | Stock available units on the observation record. | `-12` to `405` (3 negative rows; 3,860 zero rows) |
| `delivered_qty` | `INTEGER` | Source | Delivered quantity units. | `-11` to `366` (3 negative rows; 0 zero rows) |
| `units_sold` | `INTEGER` | Source | Units sold on the observation record. | `-25` to `139` (3 negative rows; 3,862 zero rows) |

> **Note:** `sales_revenue` does **not** exist in `staging.raw_fmcg_sales`.

---

## 2. Transformation Layer (`transform`)

- **Script:** `sql/04_data_cleaning.sql`

### `transform.fmcg_sales_clean` (`190,754` records)
Created from `staging.raw_fmcg_sales` using filter:
`COALESCE(units_sold, 0) >= 0 AND COALESCE(stock_available, 0) >= 0 AND COALESCE(delivered_qty, 0) >= 0`

- **Columns:** Exact same 14 source columns and PostgreSQL types as `staging.raw_fmcg_sales`.
- **Derived columns in `transform.fmcg_sales_clean`:** None (`sales_revenue` is derived downstream in `analytics.fact_sales`, not in `transform`).

### `transform.fmcg_sales_quarantine` (`3` records)
Isolates records where `units_sold < 0 OR stock_available < 0 OR delivered_qty < 0` (which may represent adjustments or synthetic data anomalies).

- **Columns:** All 14 source columns plus 1 transformed audit column:

| Column | PostgreSQL Type | Category | Description |
|---|---|---|---|
| `quarantine_reason` | `TEXT` | Transformed | Concatenated reason(s) (`CONCAT_WS('; ', ...)`): `'Negative units_sold'`, `'Negative stock_available'`, `'Negative delivered_qty'`. |

---

## 3. Analytical Layer — Star Schema (`analytics`)

- **Scripts:** `sql/05_data_modeling.sql` (dimensions) and `sql/06_fact_sales.sql` (fact table)

### Dimension Tables

#### `analytics.dim_date` (`1,076` rows)
| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `date_key` | `INTEGER` | Transformed | `PRIMARY KEY` (`pk_dim_date`), `NOT NULL` | Calendar surrogate key in `YYYYMMDD` format (`TO_CHAR(full_date, 'YYYYMMDD')::INTEGER`). |
| `full_date` | `DATE` | Source | — | Distinct calendar date from `transform.fmcg_sales_clean.date`. |
| `year` | `INTEGER` | Transformed | — | Calendar year (`EXTRACT(YEAR FROM date)::INT`). |
| `quarter` | `INTEGER` | Transformed | — | Calendar quarter `1`–`4` (`EXTRACT(QUARTER FROM date)::INT`). |
| `month` | `INTEGER` | Transformed | — | Month number `1`–`12` (`EXTRACT(MONTH FROM date)::INT`). |
| `month_name` | `TEXT` | Transformed | — | Month name (`TO_CHAR(date, 'Month')`). |
| `week_number` | `INTEGER` | Transformed | — | ISO week number (`EXTRACT(WEEK FROM date)::INT`). |
| `day_of_week` | `INTEGER` | Transformed | — | Day of week `0`–`6`, Sunday = `0` (`EXTRACT(DOW FROM date)::INT`). |
| `day_name` | `TEXT` | Transformed | — | Day name (`TO_CHAR(date, 'Day')`). |

#### `analytics.dim_product` (`30` rows)
| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `product_key` | `BIGINT` | Transformed | `PRIMARY KEY` (`pk_dim_product`), `GENERATED ALWAYS AS IDENTITY` | Surrogate product key. |
| `sku` | `VARCHAR(20)` | Source | — | Distinct Stock Keeping Unit code. |
| `brand` | `VARCHAR(50)` | Source | — | Product brand. |
| `segment` | `VARCHAR(50)` | Source | — | Product segment. |
| `category` | `VARCHAR(50)` | Source | — | Product category. |

#### `analytics.dim_channel` (`3` rows)
| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `channel_key` | `BIGINT` | Transformed | `PRIMARY KEY` (`pk_dim_channel`), `GENERATED ALWAYS AS IDENTITY` | Surrogate channel key. |
| `channel` | `VARCHAR(30)` | Source | — | Sales channel (`Discount`, `E-commerce`, `Retail`). |

#### `analytics.dim_region` (`3` rows)
| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `region_key` | `BIGINT` | Transformed | `PRIMARY KEY` (`pk_dim_region`), `GENERATED ALWAYS AS IDENTITY` | Surrogate region key. |
| `region` | `VARCHAR(30)` | Source | — | Geographic region (`PL-Central`, `PL-North`, `PL-South`). |

#### `analytics.dim_pack_type` (`3` rows)
| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `pack_type_key` | `BIGINT` | Transformed | `PRIMARY KEY` (`pk_dim_pack_type`), `GENERATED ALWAYS AS IDENTITY` | Surrogate pack type key. |
| `pack_type` | `VARCHAR(30)` | Source | — | Packaging type (`Carton`, `Multipack`, `Single`). |

### Fact Table

#### `analytics.fact_sales` (`190,754` rows)
- **Surrogate Primary Key:** `sales_key` (`pk_fact_sales`)
- **Enforced Grain (`uq_fact_sales_grain`):** Unique combination of `(date_key, product_key, channel_key, region_key, pack_type_key)`

| Column | PostgreSQL Type | Category | Key / Constraint | Description |
|---|---|---|---|---|
| `sales_key` | `BIGINT` | Transformed | `PRIMARY KEY` (`pk_fact_sales`), `GENERATED ALWAYS AS IDENTITY` | Surrogate primary key uniquely identifying each fact row. |
| `date_key` | `INTEGER` | Transformed | `FOREIGN KEY` (`fk_sales_date`) → `analytics.dim_date(date_key)`; part of `uq_fact_sales_grain` | Date dimension foreign key. |
| `product_key` | `BIGINT` | Transformed | `FOREIGN KEY` (`fk_sales_product`) → `analytics.dim_product(product_key)`; part of `uq_fact_sales_grain` | Product dimension foreign key. |
| `channel_key` | `BIGINT` | Transformed | `FOREIGN KEY` (`fk_sales_channel`) → `analytics.dim_channel(channel_key)`; part of `uq_fact_sales_grain` | Channel dimension foreign key. |
| `region_key` | `BIGINT` | Transformed | `FOREIGN KEY` (`fk_sales_region`) → `analytics.dim_region(region_key)`; part of `uq_fact_sales_grain` | Region dimension foreign key. |
| `pack_type_key` | `BIGINT` | Transformed | `FOREIGN KEY` (`fk_sales_pack_type`) → `analytics.dim_pack_type(pack_type_key)`; part of `uq_fact_sales_grain` | Pack type dimension foreign key. |
| `price_unit` | `NUMERIC(10, 2)` | Source | — | Unit price carried from `transform.fmcg_sales_clean`. |
| `promotion_flag` | `SMALLINT` | Source | — | Promotion indicator (`0` or `1`) carried from `transform.fmcg_sales_clean`. |
| `delivery_days` | `SMALLINT` | Source | — | Delivery lead time in days (`1`–`5`) carried from `transform.fmcg_sales_clean`. |
| `stock_available` | `INTEGER` | Source | — | Stock available units carried from `transform.fmcg_sales_clean`. |
| `delivered_qty` | `INTEGER` | Source | — | Delivered quantity units carried from `transform.fmcg_sales_clean`. |
| `units_sold` | `INTEGER` | Source | — | Units sold carried from `transform.fmcg_sales_clean`. |
| `sales_revenue` | `NUMERIC` | **Derived Analytical Metric** | — | Calculated in `analytics.fact_sales` as `price_unit * units_sold`. Estimated revenue assuming `price_unit` is selling price per unit; not profit or margin. |

---

## 4. Reporting Views (`reporting`)

- **Script:** `sql/07_analytical_views.sql` (validated in `sql/08_validation.sql`)

| View | Rows | Columns & Formulas |
|---|---:|---|
| `reporting.vw_monthly_sales` | 36 | `year`, `month`, `month_date` (`TO_DATE(year \|\| '-' \|\| LPAD(month::TEXT, 2, '0') \|\| '-01', 'YYYY-MM-DD')`), `total_units_sold` (`SUM(units_sold)`), `total_revenue` (`SUM(sales_revenue)`), `total_transactions` (`COUNT(*)` — sales record count, no transaction ID exists), `average_unit_price` (`AVG(price_unit)`). |
| `reporting.vw_product_performance` | 30 | `sku`, `brand`, `segment`, `category`, `total_units_sold` (`SUM(units_sold)`), `total_revenue` (`SUM(sales_revenue)`), `total_records` (`COUNT(*)`), `average_unit_price` (`AVG(price_unit)`). |
| `reporting.vw_regional_channel_performance` | 9 | `region`, `channel`, `total_units_sold` (`SUM(units_sold)`), `total_revenue` (`SUM(sales_revenue)`), `total_records` (`COUNT(*)`), `average_delivery_days` (`AVG(delivery_days)`). |
| `reporting.vw_promotion_performance` | 2 | `promotion_flag`, `promotion_status` (`CASE WHEN promotion_flag = 1 THEN 'Promotion' ELSE 'No Promotion' END`), `total_records` (`COUNT(*)`), `total_units_sold` (`SUM(units_sold)`), `total_revenue` (`SUM(sales_revenue)`), `average_units_sold` (`AVG(units_sold)`), `average_unit_price` (`AVG(price_unit)`). |
| `reporting.vw_operational_performance` | 108 | `year`, `month`, `region`, `average_stock_available` (`AVG(stock_available)`), `total_delivered_qty` (`SUM(delivered_qty)`), `total_units_sold` (`SUM(units_sold)`), `average_delivery_days` (`AVG(delivery_days)`). |

> **Excluded dimensions/metrics (not present in source data):** Customer identifiers (`DimCustomer`), unit cost / COGS / profit / gross margin, explicit discount percentage or discount amount, and native delivery SLA / on-time delivery target flags.
