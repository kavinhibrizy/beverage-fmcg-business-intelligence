# Data Quality Report — `FMCG_2022_2024.csv`

**Inspection Scope:** Full scan of `FMCG_2022_2024.csv` (`190,758` lines = `1` header + `190,757` data records).

---

## 1. Quality Summary Scorecard

| Check | Result | Status | Notes |
|---|---|---|---|
| Structural integrity (14 columns/row) | 0 malformed rows | Pass | Every row parses cleanly with 14 fields. |
| Missing / NULL / NA values | 0 missing values | Pass | Checked empty strings, whitespace, `NULL`, `NA`, `N/A`, `NaN`, `None`. |
| Leading / trailing whitespace | 0 occurrences | Pass | All text fields are pre-trimmed. |
| Exact full-row duplicates | 0 duplicates | Pass | All 190,757 rows are distinct. |
| Composite grain `(date, sku, channel, region)` | 0 duplicates | Pass | Confirmed 100% unique natural primary key. |
| Calendar date continuity (`2022-01-21`–`2024-12-31`) | 0 missing days | Pass | 1,076 consecutive days present. |
| `sku` → `(brand, segment, category)` 1:1 consistency | 0 conflicts | Pass | All 30 SKUs map uniquely to one brand, segment, and category. |
| `price_unit > 0` | 0 violations | Pass | Min `1.50`, max `9.00`. |
| `delivery_days > 0` | 0 violations | Pass | Integer values `1` to `5`. |
| Non-negative quantities (`stock_available`, `delivered_qty`, `units_sold`) | **3 violations** | **Quarantine** | Simultaneous negative stock, delivery, and sales values. |
| `units_sold <= stock_available` | 0 violations | Pass | Sales never exceed available stock. |

---

## 2. Detailed Issues & Remediation Rules

### Issue 1: Negative Stock, Delivered, and Sold Quantities (3 Records)
Three rows contain negative values across `stock_available`, `delivered_qty`, and `units_sold` simultaneously:

1. **Line 70,491:** `2023-07-26 | SN-028 | SnBrand2 | SnackBar-Seg1 | SnackBar | Discount | PL-South | Single | price=2.91 | promo=0 | delivery_days=5 | stock=-2 | delivered=-3 | sold=-3`
2. **Line 83,503:** `2023-09-21 | SN-010 | SnBrand2 | SnackBar-Seg2 | SnackBar | Retail | PL-Central | Carton | price=8.60 | promo=1 | delivery_days=4 | stock=-12 | delivered=-11 | sold=-25`
3. **Line 123,635:** `2024-03-14 | RE-007 | ReBrand4 | ReadyMeal-Seg1 | ReadyMeal | Discount | PL-Central | Carton | price=2.38 | promo=0 | delivery_days=4 | stock=-6 | delivered=-7 | sold=-8`

- **Impact if left uncleaned:** Produces negative daily revenue and distorts inventory availability and stockout calculations.
- **Remediation:** Preserve all 190,757 rows in `staging.raw_fmcg_sales`. During transformation, route these 3 rows into `transform.fmcg_sales_quarantine` with `quarantine_reason`, leaving `190,754` valid rows in `transform.fmcg_sales_clean` and `analytics.fact_sales`.

### Issue 2: Zero-Stock / Zero-Sales Rows (3,860 + 2 Records)
- `3,860` rows (~2.02% of dataset) have `stock_available = 0`, and all `3,860` also have `units_sold = 0` (`stock_available = 0 AND units_sold > 0` occurs `0` times).
- `2` additional rows have `units_sold = 0` with `stock_available > 0` (`3,862` total zero-unit rows).
- **Remediation:** Retain in `transform.fmcg_sales_clean` and `analytics.fact_sales`; flag `is_stockout = (stock_available = 0)` for stockout rate KPIs.

### Issue 3: Partial 2022 Coverage & Staggered SKU Launches (Analytical Caveat)
- `2022` begins on `2022-01-21` (20 days missing from Jan 2022) and has `29,248` rows vs. `77,549` in `2023` and `83,960` in `2024`.
- 20 SKUs start at staggered dates during `2022`; the remaining 10 SKUs launch between `2023-01-08` and `2023-05-26`.
- **Remediation:** Do not delete or backfill synthetic 2022 rows. Document this explicitly alongside YoY revenue growth metrics.
