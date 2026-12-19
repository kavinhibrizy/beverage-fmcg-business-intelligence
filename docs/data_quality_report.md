# Data Quality Report — `FMCG_2022_2024.csv` & PostgreSQL Pipeline

**Inspection Scope:** Full scan of `FMCG_2022_2024.csv` (`190,758` lines = `1` header + `190,757` data records) reconciled against the implemented PostgreSQL scripts (`sql/01_database_setup.sql` through `sql/08_validation.sql`).

> **Scope Clarification:** The dataset does **not** contain transaction IDs, cost/COGS, profit, or gross margin fields. All quality checks operate strictly on the 14 available source columns and the implemented PostgreSQL schema.

---

## 1. Quality Summary Scorecard

### A. Implemented SQL Quality & Integrity Checks (`03_data_quality_checks.sql`, `04_data_cleaning.sql`, `08_validation.sql`)

| Check | SQL Script | Result | Status | Notes |
|---|---|---|---|---|
| Missing / NULL / blank critical values (`date`, `sku`, `price_unit`, `units_sold`, `stock_available`, `delivered_qty`) | `03_data_quality_checks.sql` | 0 violations | Pass | Checked with `IS NULL` and `TRIM(sku) = ''`. |
| Invalid prices (`price_unit IS NULL OR price_unit <= 0`) | `03_data_quality_checks.sql` | 0 violations | Pass | All unit prices are positive (`1.50` to `9.00`). |
| Duplicate business grain `(date, sku, channel, region, pack_type)` | `03_data_quality_checks.sql` | 0 duplicates | Pass | Confirmed 100% unique natural business grain. |
| SKU hierarchy consistency (`brand`, `segment`, `category` per `sku`) | `03_data_quality_checks.sql` | 0 conflicts on `brand`/`segment`/`category` | Informational | Each of the 30 SKUs maps 1:1 to `brand`, `segment`, and `category`; `pack_type` has 3 distinct values per SKU because SKUs are sold across `Carton`, `Multipack`, and `Single`. |
| `promotion_flag` domain check | `03_data_quality_checks.sql` | 2 valid values (`0`, `1`) | Pass | `0`: 162,296 rows; `1`: 28,461 rows. |
| Negative quantities (`units_sold`, `stock_available`, `delivered_qty`) | `03_data_quality_checks.sql`, `04_data_cleaning.sql` | 3 rows isolated | Quarantined | Routed to `transform.fmcg_sales_quarantine`; `0` negative rows remain in `transform.fmcg_sales_clean`. |
| Layer row count reconciliation | `04_data_cleaning.sql`, `06_fact_sales.sql` | `190,757 = 190,754 + 3` | Pass | Raw (`190,757`) = Clean (`190,754`) + Quarantine (`3`); `analytics.fact_sales` (`190,754`). |
| Star schema PK, FK & grain uniqueness `(date_key, product_key, channel_key, region_key, pack_type_key)` | `06_fact_sales.sql`, `08_validation.sql` | 190,754 unique combinations | Pass | Enforced by `pk_fact_sales`, 5 dimension FKs, and `uq_fact_sales_grain`. |
| Reporting view row counts | `07_analytical_views.sql`, `08_validation.sql` | 36 / 30 / 9 / 2 / 108 | Pass | `vw_monthly_sales` (36), `vw_product_performance` (30), `vw_regional_channel_performance` (9), `vw_promotion_performance` (2), `vw_operational_performance` (108). |

### B. Initial CSV Profiling Checks (Pre-Import Inspection)

| Check | Result | Status | Notes |
|---|---|---|---|
| Structural integrity (14 columns/row) | 0 malformed rows | Pass | All 190,757 data rows parse cleanly. |
| Leading / trailing whitespace | 0 occurrences | Pass | All source text values are pre-trimmed. |
| Exact full-row duplicates | 0 duplicates | Pass | All 190,757 rows are distinct. |
| Calendar date continuity (`2022-01-21`–`2024-12-31`) | 0 missing days | Pass | 1,076 consecutive days across 36 calendar months. |
| `delivery_days > 0` | 0 violations | Pass | Integer values `1` to `5`. |
| `units_sold <= stock_available` | 0 violations | Pass | Observed sales never exceed `stock_available`. |

---

## 2. Detailed Findings & Implemented Handling

### Finding 1: Records with Negative Values (3 Records Quarantined)
Three records contain simultaneous negative values across `stock_available`, `delivered_qty`, and `units_sold`:

1. **Line 70,491:** `2023-07-26 | SN-028 | SnBrand2 | SnackBar-Seg1 | SnackBar | Discount | PL-South | Single | price=2.91 | promo=0 | delivery_days=5 | stock=-2 | delivered=-3 | sold=-3`
2. **Line 83,503:** `2023-09-21 | SN-010 | SnBrand2 | SnackBar-Seg2 | SnackBar | Retail | PL-Central | Carton | price=8.60 | promo=1 | delivery_days=4 | stock=-12 | delivered=-11 | sold=-25`
3. **Line 123,635:** `2024-03-14 | RE-007 | ReBrand4 | ReadyMeal-Seg1 | ReadyMeal | Discount | PL-Central | Carton | price=2.38 | promo=0 | delivery_days=4 | stock=-6 | delivered=-7 | sold=-8`

- **Neutral interpretation:** These three records should not be assumed to be confirmed data-entry errors; they may represent inventory/returns adjustments or synthetic data anomalies and require business interpretation before any permanent correction.
- **Implemented handling (`sql/04_data_cleaning.sql`):** All `190,757` original records remain untouched in `staging.raw_fmcg_sales`. The 3 negative-value records are isolated in `transform.fmcg_sales_quarantine` with `quarantine_reason` (`Negative units_sold; Negative stock_available; Negative delivered_qty`), while the remaining `190,754` non-negative records populate `transform.fmcg_sales_clean` and `analytics.fact_sales`.

### Finding 2: Zero-Stock & Zero-Sales Observations (`3,860` + `2` Records)
- `3,860` records (~2.02% of the raw dataset) have `stock_available = 0`, and all `3,860` also have `units_sold = 0`.
- `2` additional records have `units_sold = 0` with `stock_available > 0` (`3,862` total zero-unit records).
- **Implemented handling & analytical note:** All valid zero-stock and zero-sales records are retained in `transform.fmcg_sales_clean` and `analytics.fact_sales`. There is **no** `is_stockout` column implemented in the PostgreSQL tables; if stockout analysis is pursued in future BI work, it would require a derived analytical indicator based on `stock_available = 0` (validated against the business definition of stockout).

### Finding 3: Grain Alignment Across Layers
- **Business grain (source/clean):** Verified unique on `(date, sku, channel, region, pack_type)` in `sql/03_data_quality_checks.sql`.
- **Analytical fact grain (`analytics.fact_sales`):** Uses surrogate dimension keys `(date_key, product_key, channel_key, region_key, pack_type_key)` enforced by constraint `uq_fact_sales_grain` in `sql/06_fact_sales.sql`, with surrogate primary key `sales_key` (`pk_fact_sales`) and foreign keys to `dim_date`, `dim_product`, `dim_channel`, `dim_region`, and `dim_pack_type`.

### Finding 4: Partial 2022 Coverage & Staggered SKU Launches (Analytical Caveat)
- `2022` begins on `2022-01-21` (20 days absent from January 2022) and contains `29,248` rows compared to `77,549` in `2023` and `83,960` in `2024`.
- `20` SKUs start at staggered dates during `2022`; the remaining `10` SKUs (`SN-013`, `YO-020`, `SN-019`, `MI-002`, `MI-011`, `YO-024`, `MI-008`, `SN-028`, `YO-018`, `SN-030`) enter between `2023-01-08` and `2023-05-26`.
- **Implemented handling:** No synthetic 2022 rows are backfilled. Year-over-year comparisons (especially 2023 vs. 2022) must account for this SKU expansion and partial-year effect.

---

## 3. Proposed Future Improvements (Not Yet Implemented)

The following enhancements are not part of the current SQL scripts (`01`–`08`) and may be considered in future iterations:
1. **Trim `TO_CHAR` date labels in `analytics.dim_date`:** `TO_CHAR(date, 'Month')` and `TO_CHAR(date, 'Day')` in `05_data_modeling.sql` produce blank-padded `TEXT`; wrapping in `TRIM(...)` or trimming in Power Query improves slicer display.
2. **Add natural-key `UNIQUE` constraints on dimensions:** Enforce `UNIQUE` on `dim_product(sku)`, `dim_channel(channel)`, `dim_region(region)`, and `dim_pack_type(pack_type)` in addition to surrogate PKs.
3. **Separate SKU hierarchy vs. pack-type check in `03_data_quality_checks.sql`:** Split `COUNT(DISTINCT pack_type) > 1` out of query 5 so the SKU-to-`(brand, segment, category)` 1:1 check returns 0 rows cleanly on pass.
4. **Optional zero-stock indicator in BI/views:** If required for Page 3 of the planned Power BI dashboard, define a DAX measure or SQL view column counting `stock_available = 0` records with an explicit business definition.
5. **Like-for-like YoY comparison view:** Add a reporting view filtering to SKUs active across comparable full periods to separate organic growth from 2023 SKU launches.
