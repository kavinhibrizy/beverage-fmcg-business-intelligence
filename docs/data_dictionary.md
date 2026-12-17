# Data Dictionary — FMCG Business Intelligence (`fmcg_business_intelligence`)

## 1. Raw Source (`staging.raw_fmcg_sales`)

Source file: `data/raw/FMCG_2022_2024.csv` (190,757 records, 14 columns).
Natural composite key: `(date, sku, channel, region)`.

| Column | PostgreSQL Type | Nullable | Description | Observed Values / Range |
|---|---|---|---|---|
| `date` | `DATE` | No | Transaction/observation calendar date (`YYYY-MM-DD`). | `2022-01-21` to `2024-12-31` (1,076 distinct dates) |
| `sku` | `VARCHAR(20)` | No | Stock Keeping Unit identifier. Maps 1:1 to `(brand, segment, category)`. | 30 distinct SKUs (`JU-021` to `YO-029`) |
| `brand` | `VARCHAR(50)` | No | Product brand name. Each brand belongs to 1 category (8 span multiple segments). | 14 distinct brands |
| `segment` | `VARCHAR(50)` | No | Sub-category product segment (`<Category>-Seg1/2/3`). | 13 distinct segments |
| `category` | `VARCHAR(50)` | No | Top-level product category. | 5 values: `Juice`, `Milk`, `ReadyMeal`, `SnackBar`, `Yogurt` |
| `channel` | `VARCHAR(30)` | No | Sales distribution channel. | 3 values: `Discount`, `E-commerce`, `Retail` |
| `region` | `VARCHAR(30)` | No | Geographic sales region. | 3 values: `PL-Central`, `PL-North`, `PL-South` |
| `pack_type` | `VARCHAR(30)` | No | Packaging format for the observation. Each SKU appears across all 3 pack types. | 3 values: `Carton`, `Multipack`, `Single` |
| `price_unit` | `NUMERIC(10, 2)` | No | Selling price per unit. | `1.50` to `9.00` (751 distinct values) |
| `promotion_flag` | `SMALLINT` | No | Promotional indicator (`1` = promoted, `0` = non-promoted). | `0` (162,296 rows), `1` (28,461 rows) |
| `delivery_days` | `SMALLINT` | No | Observed delivery lead time in days. | `1` to `5` |
| `stock_available` | `INTEGER` | No | Available stock units on the given date/channel/region. | `-12` to `405` (3 negative rows; 3,860 zero rows) |
| `delivered_qty` | `INTEGER` | No | Units delivered in replenishment/distribution. | `-11` to `366` (3 negative rows; 0 zero rows) |
| `units_sold` | `INTEGER` | No | Units sold on that date/SKU/channel/region. | `-25` to `139` (3 negative rows; 3,862 zero rows) |

---

## 2. Transformation Layer (`transform`)

### `transform.fmcg_sales_clean`
Contains all validated records (`stock_available >= 0 AND delivered_qty >= 0 AND units_sold >= 0 AND price_unit > 0 AND delivery_days > 0`), with standardized types and derived columns:

| Derived Column | PostgreSQL Type | Formula / Rule | Business Definition |
|---|---|---|---|
| `revenue` | `NUMERIC(14, 2)` | `ROUND(units_sold * price_unit, 2)` | Gross daily sales revenue derived from unit price and units sold. |
| `is_promoted` | `BOOLEAN` | `promotion_flag = 1` | Boolean promotion indicator for readable filtering. |
| `is_stockout` | `BOOLEAN` | `stock_available = 0` | Flags zero-stock observations (all 3,860 have `units_sold = 0`). |

### `transform.fmcg_sales_quarantine`
Holds excluded anomalous records (expected: 3 rows with negative `stock_available`, `delivered_qty`, and `units_sold`) plus:
- `quarantine_reason` (`TEXT`): Explains which validation rule failed.
- `quarantined_at` (`TIMESTAMPTZ`): Timestamp when the record was isolated.

---

## 3. Analytical Star Schema (`analytics`)

- **`analytics.dim_date`**: Calendar dimension (`2022-01-21` to `2024-12-31`), keyed by `date_key` (`INTEGER`, `YYYYMMDD`). Includes `full_date`, `year`, `quarter`, `month_number`, `month_name`, `year_month`, `week_of_year`, `day_of_week`, `day_name`, `is_weekend`.
- **`analytics.dim_product`**: Product dimension keyed by `sku_key` (`SERIAL`) and natural key `sku` (`UNIQUE`), holding `brand`, `segment`, `category`.
- **`analytics.dim_channel`**: Channel dimension keyed by `channel_key` (`SERIAL`) and natural key `channel` (`UNIQUE`).
- **`analytics.dim_region`**: Region dimension keyed by `region_key` (`SERIAL`) and natural key `region` (`UNIQUE`).
- **`analytics.dim_pack_type`**: Pack format dimension keyed by `pack_type_key` (`SERIAL`) and natural key `pack_type` (`UNIQUE`).
- **`analytics.fact_sales`**: Transaction/observation fact table at unique composite grain `(date_key, sku_key, channel_key, region_key)`, storing `pack_type_key`, `price_unit`, `promotion_flag`, `is_promoted`, `delivery_days`, `stock_available`, `delivered_qty`, `units_sold`, `revenue`, `is_stockout`.

> **Excluded dimensions/metrics (not supported by source data):** `DimCustomer`, unit cost / COGS / profit margin, explicit discount percentage/amount, native SLA on-time delivery flag, and external market share.
