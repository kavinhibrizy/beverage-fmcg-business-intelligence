# Dataset Documentation — FMCG Daily Sales Data (2022–2024)

## 1. Source & File Overview

- **Original file:** `FMCG_2022_2024.csv` (preserved untouched)
- **Raw data copy:** `data/raw/FMCG_2022_2024.csv` (exact SHA-256 verified copy)
- **File size:** 17,747,435 bytes (~16.93 MB)
- **Total lines:** 190,758 (1 header row + **190,757 data rows**)
- **Malformed rows:** 0
- **Source:** Kaggle — *FMCG Daily Sales Data 2022–2024* (`beatafaron/fmcg-daily-sales-data-to-2022-2024`)

---

## 2. Actual Schema & Observed Profile

| # | Column Name | Observed Values / Range | Distinct Count | Missing Values | Target PostgreSQL Type |
|---|---|---|---:|---:|---|
| 1 | `date` | `2022-01-21` to `2024-12-31` (`YYYY-MM-DD`) | 1,076 | 0 | `DATE` |
| 2 | `sku` | `JU-021` to `YO-029` | 30 | 0 | `VARCHAR(20)` |
| 3 | `brand` | 14 brands (`JuBrand3`, `MiBrand1`–`4`, `ReBrand1`/`2`/`4`, `SnBrand2`–`3`, `YoBrand1`–`4`) | 14 | 0 | `VARCHAR(50)` |
| 4 | `segment` | 13 segments (`<Category>-Seg1/2/3`) | 13 | 0 | `VARCHAR(50)` |
| 5 | `category` | `Juice`, `Milk`, `ReadyMeal`, `SnackBar`, `Yogurt` | 5 | 0 | `VARCHAR(50)` |
| 6 | `channel` | `Discount`, `E-commerce`, `Retail` | 3 | 0 | `VARCHAR(30)` |
| 7 | `region` | `PL-Central`, `PL-North`, `PL-South` | 3 | 0 | `VARCHAR(30)` |
| 8 | `pack_type` | `Carton`, `Multipack`, `Single` | 3 | 0 | `VARCHAR(30)` |
| 9 | `price_unit` | `1.50` to `9.00` (0 zero/negative) | 751 | 0 | `NUMERIC(10, 2)` |
| 10 | `promotion_flag` | `0` (162,296 rows), `1` (28,461 rows) | 2 | 0 | `SMALLINT` |
| 11 | `delivery_days` | `1` to `5` (`1`: 38,129; `2`: 37,813; `3`: 38,023; `4`: 38,586; `5`: 38,206) | 5 | 0 | `SMALLINT` |
| 12 | `stock_available` | `-12` to `405` (3 negative; 3,860 zero) | 355 | 0 | `INTEGER` |
| 13 | `delivered_qty` | `-11` to `366` (3 negative; 0 zero) | 321 | 0 | `INTEGER` |
| 14 | `units_sold` | `-25` to `139` (3 negative; 3,862 zero) | 135 | 0 | `INTEGER` |

---

## 3. Row Distribution & Grain

- **Rows by year:**
  - `2022`: 29,248 rows (`2022-01-21` to `2022-12-31`)
  - `2023`: 77,549 rows (`2023-01-01` to `2023-12-31`)
  - `2024`: 83,960 rows (`2024-01-01` to `2024-12-31`)
- **Date continuity:** 0 missing calendar dates between `2022-01-21` and `2024-12-31` (1,076 consecutive days).
- **Duplicate check:**
  - Exact full-row duplicates: **0**
  - Composite key `(date, sku, channel, region)` duplicates: **0**
  - **Confirmed grain:** One record per `(date, sku, channel, region)`.
- **Hierarchy checks:**
  - Every `sku` maps 1:1 to `(brand, segment, category)` (0 conflicts across 30 SKUs).
  - Every `brand` maps to 1 `category`, while 8 brands span multiple `segment`s.
  - Every `sku` appears across all 3 `pack_type` values (`Carton`, `Multipack`, `Single`), so `pack_type` belongs at the transaction/fact grain rather than `dim_product`.

---

## 4. Data Quality Issues Identified

1. **Negative quantity anomalies (3 rows):**
   - Line 70491: `2023-07-26,SN-028,SnBrand2,SnackBar-Seg1,SnackBar,Discount,PL-South,Single,2.91,0,5,-2,-3,-3`
   - Line 83503: `2023-09-21,SN-010,SnBrand2,SnackBar-Seg2,SnackBar,Retail,PL-Central,Carton,8.6,1,4,-12,-11,-25`
   - Line 123635: `2024-03-14,RE-007,ReBrand4,ReadyMeal-Seg1,ReadyMeal,Discount,PL-Central,Carton,2.38,0,4,-6,-7,-8`
   - **Handling plan:** Preserve in `staging`, quarantine/exclude from clean analytical aggregations in `transform` with documented reason.
2. **Zero-stock & zero-sales observations:**
   - 3,860 rows have `stock_available = 0`, and all 3,860 also have `units_sold = 0` (0 rows have `units_sold > stock_available`).
   - 2 additional rows have `units_sold = 0` with `stock_available > 0` (3,862 total zero-unit rows).
3. **Staggered SKU introduction & partial 2022 year:**
   - Dataset begins `2022-01-21` (missing Jan 1–20, 2022).
   - 20 SKUs start at various dates in 2022; the remaining 10 SKUs (`SN-013`, `YO-020`, `SN-019`, `MI-002`, `MI-011`, `YO-024`, `MI-008`, `SN-028`, `YO-018`, `SN-030`) enter between `2023-01-08` and `2023-05-26`.
   - YoY growth calculations (especially 2023 vs. 2022) must note this expansion effect.

---

## 5. Analytical Limitations & Assumptions

- **Multi-category FMCG scope:** Covers `Yogurt` (72,707 rows), `Milk` (44,595), `ReadyMeal` (34,236), `SnackBar` (32,276), and `Juice` (6,943 — 1 SKU `JU-021`) across Polish regions (`PL-Central`, `PL-North`, `PL-South`), not pure beverage/CCEP internal data.
- **No `revenue` column:** Computed as `units_sold * price_unit`.
- **No customer identifiers:** Customer/account segmentation is limited to `channel` and `region`; no `DimCustomer` will be created.
- **No discount rate/amount:** Only `promotion_flag` (`0`/`1`) and `price_unit` exist; discount depth cannot be directly measured.
- **No delivery SLA target or on-time flag:** Delivery performance uses `delivery_days` (1–5) and `delivered_qty` vs. `units_sold`; any SLA threshold (e.g., `<= 3 days`) is an explicit analytical assumption.
- **No unit cost / COGS:** Profit and margin analysis is out of scope.

---

## 6. Recommended PostgreSQL Schema (`fmcg_business_intelligence`)

1. **`staging.raw_fmcg_sales`**: Exact 14-column raw import (190,757 rows).
2. **`transform.fmcg_sales_clean`** & **`transform.fmcg_sales_quarantine`**: Typed, standardized data with derived `revenue`, `is_stockout`, and the 3 negative rows separated for auditability.
3. **`analytics` Star Schema:**
   - `analytics.fact_sales` (grain: `date_key, sku_key, channel_key, region_key`)
   - `analytics.dim_date`
   - `analytics.dim_product` (`sku`, `brand`, `segment`, `category`)
   - `analytics.dim_channel`
   - `analytics.dim_region`
   - `analytics.dim_pack_type`
