# FMCG Business Intelligence & Analytics System

An end-to-end enterprise-style Business Intelligence & Data Engineering portfolio project built with **PostgreSQL**, **SQL**, **Power BI Desktop**, and **GitHub**. The system models commercial sales, SKU/brand performance, inventory availability, distribution delivery, and promotional effectiveness for a multi-category FMCG distribution business.

> **Disclaimer:** Inspired by enterprise beverage & FMCG bottling/distribution workflows (such as Coca-Cola Europacific Partners), this project uses the public Kaggle dataset [*FMCG Daily Sales Data 2022–2024*](https://www.kaggle.com/datasets/beatafaron/fmcg-daily-sales-data-to-2022-2024) and does **not** use or represent any proprietary company data.

---

## Tech Stack

- **Database & ETL:** PostgreSQL 19 (`staging`, `transform`, `analytics`, and `reporting` schemas)
- **Analytics & Querying:** Progressive SQL (aggregations, joins, CTEs, window functions, reusable BI views)
- **BI & Visualization:** Power BI Desktop (Star Schema model, DAX measures, 4-page executive & operational dashboard)
- **Documentation & Version Control:** Markdown, Git, GitHub

---

## Dataset Summary (Verified Inspection)

- **Source:** Kaggle — *FMCG Daily Sales Data 2022–2024* (`FMCG_2022_2024.csv`, gitignored raw file)
- **Volume:** `190,757` data rows across `14` columns (`0` malformed rows, `0` missing values, `0` duplicates)
- **Date Range:** `2022-01-21` to `2024-12-31` (`1,076` consecutive calendar days)
- **Confirmed Natural Grain:** `(date, sku, channel, region)` — `0` duplicate keys
- **Coverage:**
  - `30` SKUs across `14` brands, `13` segments, and `5` categories (`Juice`, `Milk`, `ReadyMeal`, `SnackBar`, `Yogurt`)
  - `3` sales channels (`Retail`, `Discount`, `E-commerce`)
  - `3` regions (`PL-Central`, `PL-North`, `PL-South`)
  - `3` pack types (`Single`, `Multipack`, `Carton`)
- **Key Data Quality Findings:**
  - `3` rows contain simultaneous negative `stock_available`, `delivered_qty`, and `units_sold` (to be quarantined in `transform.fmcg_sales_quarantine`).
  - `3,860` rows have `stock_available = 0` (and `units_sold = 0`), used to track stockout risk.
  - `2022` begins `2022-01-21` and only `20` of `30` SKUs are active in 2022 (the remaining `10` launch between Jan–May 2023), which is documented for YoY comparisons.

Detailed inspection docs:
- [Dataset Documentation](docs/dataset_documentation.md)
- [Data Dictionary](docs/data_dictionary.md)
- [Data Quality Report](docs/data_quality_report.md)

---

## Database Architecture (`fmcg_business_intelligence`)

```text
Raw CSV (190,757 rows)
   │
   ▼
[staging]    staging.raw_fmcg_sales          (1:1 untouched raw import)
   │
   ▼
[transform]  transform.fmcg_sales_clean      (190,754 typed rows + derived revenue, flags)
             transform.fmcg_sales_quarantine (3 negative-quantity rows isolated)
   │
   ▼
[analytics]  Star Schema for Power BI
             ├── analytics.fact_sales        (grain: date_key, sku_key, channel_key, region_key)
             ├── analytics.dim_date
             ├── analytics.dim_product       (sku, brand, segment, category)
             ├── analytics.dim_channel
             ├── analytics.dim_region
             └── analytics.dim_pack_type
   │
   ▼
[reporting]  Reusable SQL analytical views for Power BI & KPI validation
```

### Analytical Scope & Limitations
To preserve analytical integrity, no synthetic fields are invented:
- `revenue` is derived strictly as `units_sold * price_unit`.
- No `customer_id`, `discount_pct`, `COGS/margin`, or native `on_time_delivery` target exists in the source data; customer analysis is scoped to `channel` and `region`, and delivery performance is analyzed via `delivery_days` (`1`–`5` days) and `delivered_qty` vs. `units_sold`.

---

## Planned Business & Dashboard Scope

1. **Page 1 — Executive Overview:** Revenue, volume, transactions, ASP, growth trends, regional/brand/channel mix, Top 10 SKUs.
2. **Page 2 — Product & Brand Intelligence:** SKU ranking, ABC contribution, brand/category share, SKU matrix, monthly trends.
3. **Page 3 — Inventory & Distribution:** Stock availability, stockout rate, delivered quantity, delivery lead-time distribution by region.
4. **Page 4 — Promotion & Commercial Analytics:** Promoted vs. non-promoted performance, price/volume dynamics, regional promotion mix.

---

## Repository Structure

```text
beverage-fmcg-business-intelligence/
├── data/
│   ├── raw/                  # Original unmodified CSV (gitignored)
│   └── processed/            # Cleaned outputs if needed
├── sql/                      # Progressive PostgreSQL scripts (setup -> analytical views)
├── power_bi/                 # Power BI workbook (.pbix), DAX measures doc, screenshots
│   └── dashboard_images/
├── docs/                     # Dataset docs, data dictionary, quality report, modeling & insights
├── reports/                  # Executive summary report
├── README.md
└── .gitignore
```

---

## 14-Day Execution Progress Log

| Day | Milestone | Status | Notes |
|---|---|---|---|
| Day 1 | Dataset inspection & environment setup | Completed | Inspected `FMCG_2022_2024.csv` (`190,757` rows, `14` columns), initialized Git repo, created docs in `docs/`. |
| Day 2 | PostgreSQL database creation & CSV import | In Progress | Architecture & documentation ready; awaiting PostgreSQL session auth to inspect existing schemas and load `staging` / `transform` / `analytics`. |
| Day 3 | Data profiling & data quality | Pending | |
| Day 4 | SQL fundamentals & aggregation | Pending | |
| Day 5 | SQL JOIN & business queries | Pending | |
| Day 6 | Intermediate SQL & CTEs | Pending | |
| Day 7 | Analytical SQL views & validation | Pending | |
| Day 8 | Power BI connection & Power Query | Pending | |
| Day 9 | Data modeling | Pending | |
| Day 10 | DAX development | Pending | |
| Day 11 | Executive dashboard (Page 1) | Pending | |
| Day 12 | Product & inventory dashboards (Pages 2–3) | Pending | |
| Day 13 | Promotion dashboard, validation & insights (Page 4) | Pending | |
| Day 14 | GitHub documentation & final review | Pending | |

---

## Quick Start (Local Setup)

1. Clone this repository and download the Kaggle dataset (`FMCG_2022_2024.csv`) into `data/raw/`.
2. Create or connect to a PostgreSQL database named `fmcg_business_intelligence`.
3. Run the progressive SQL scripts in `sql/` in numerical order (`01_` onward).
4. Open the Power BI Desktop workbook in `power_bi/` and refresh the PostgreSQL data source connection.
