# FMCG Business Intelligence & Analytics System — Sales & Operations Analytics

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-19-336791?logo=postgresql&logoColor=white)
![pgAdmin 4](https://img.shields.io/badge/pgAdmin-4-326690)
![SQL](https://img.shields.io/badge/SQL-Data%20Engineering%20%26%20BI-4479A1)
![Power BI](https://img.shields.io/badge/Power%20BI-PBIP%20%2F%20PBIR%20%26%20TMDL-F2C811?logo=powerbi&logoColor=black)

An end-to-end **Fast-Moving Consumer Goods (FMCG)** Business Intelligence and Data Engineering portfolio project built with **PostgreSQL**, **pgAdmin 4**, **SQL**, **Power BI Desktop (`.pbip` / PBIR / TMDL / DAX)**, and **GitHub**. The system transforms daily FMCG sales, pricing, promotion, inventory, and delivery records into a validated **Star Schema**, SQL reporting views, a semantic model with 16 DAX measures, and a four-page executive and operational Power BI dashboard.

---

## 1. Project Overview & Business Context

- **Project:** FMCG Business Intelligence — Sales & Operations Analytics
- **Domain:** Fast-Moving Consumer Goods (FMCG)
- **Business Context:** Commercial and supply-chain teams in large FMCG distribution businesses require unified visibility into revenue trends, SKU/brand performance, channel and regional mix, promotional activity, stock availability, and delivery lead times. This independent portfolio project models those enterprise analytical workflows from raw ingestion through SQL warehousing, semantic modeling, and interactive PBIR reporting.
- **Clarification / Disclaimer:** This project is an independent portfolio project inspired by enterprise FMCG sales and distribution analytics. It is **not** affiliated with Coca-Cola Europacific Partners (CCEP) and does **not** use any CCEP internal or proprietary data.

### Objectives
1. Build a reproducible, layered PostgreSQL warehouse (`staging` → `transform` → `analytics` → `reporting`) without altering raw source data.
2. Profile and assess data quality, isolating anomalous records into a transparent quarantine table.
3. Design a dimensional **Star Schema** (`analytics.fact_sales` + 5 dimension tables) with enforced primary keys, foreign keys, and unique grain constraints.
4. Expose validated SQL views in `reporting` for consistent KPI definitions and SQL-to-DAX parity validation.
5. Build a Power BI `.pbip` semantic model (TMDL, `16` DAX measures, Date Table configuration) and a validated four-page **PBIR** dashboard answering core commercial and operational questions.

---

## 2. Dataset & Source

- **Dataset:** [*FMCG Daily Sales Data 2022–2024*](https://www.kaggle.com/datasets/beatafaron/fmcg-daily-sales-data-to-2022-2024) (public Kaggle dataset, raw CSV excluded from Git via `.gitignore`)
- **Fact Coverage:** January 2022 – December 2024 (`2022-01-21` to `2024-12-31`, spanning 36 calendar months / 1,076 observation days; `analytics.dim_date` spans `2022-01-01` to `2024-12-31` across 1,096 consecutive calendar dates)

| Metric | Verified Value |
|---|---:|
| Raw Records (`staging.raw_fmcg_sales`) | 190,757 |
| Clean Records (`transform.fmcg_sales_clean` / `analytics.fact_sales`) | 190,754 |
| Quarantined Records (`transform.fmcg_sales_quarantine`) | 3 |
| Verified Total Revenue (Currency-Neutral, 2022–2024) | 19,951,543.35 |
| Verified Total Units Sold | 3,799,860 |
| Unique SKUs | 30 |
| Unique Brands | 14 |
| Unique Segments | 13 |
| Unique Categories (`Juice`, `Milk`, `ReadyMeal`, `SnackBar`, `Yogurt`) | 5 |
| Sales Channels (`Discount`, `E-commerce`, `Retail`) | 3 |
| Regions (`PL-Central`, `PL-North`, `PL-South`) | 3 |
| Pack Types (`Carton`, `Multipack`, `Single`) | 3 |

Detailed inspection artifacts:
- [Dataset Documentation](docs/dataset_documentation.md)
- [Data Dictionary](docs/data_dictionary.md)
- [Data Quality Report](docs/data_quality_report.md)
- [Report Specification (`_brief/report-spec.md`)](_brief/report-spec.md)

---

## 3. Tools & Technologies

- **Database & ETL:** PostgreSQL 19 (`staging`, `transform`, `analytics`, and `reporting` schemas)
- **Database Administration:** pgAdmin 4 (schema management, query execution, CSV import)
- **Analytics & Modeling:** SQL (data profiling, quality checks, star schema DDL, views, constraint validation)
- **BI & Semantic Modeling:** Power BI Desktop (`.pbip` project format, TMDL semantic model, 16 DAX measures, Import mode)
- **Report Authoring & Design:** Enhanced **PBIR** report definition (`1920 × 1080`, 4 pages, 72 visuals, custom `Executive Analytical` theme, native `actionButton` navigation, custom registered SVG combination logo)
- **Documentation & Version Control:** Markdown, Mermaid, Git, GitHub

---

## 4. Data Pipeline

```mermaid
flowchart LR
    A["Raw CSV<br/>(FMCG_2022_2024.csv)<br/>190,757 rows"] --> B["Staging Layer<br/>staging.raw_fmcg_sales<br/>190,757 rows"]
    B --> C["Transform Layer<br/>transform.fmcg_sales_clean (190,754)<br/>transform.fmcg_sales_quarantine (3)"]
    C --> D["Analytics Layer<br/>Star Schema<br/>fact_sales + 5 Dimensions"]
    D --> E["Reporting Layer<br/>5 Validated SQL Views"]
    D --> F["Power BI Semantic Model<br/>TMDL Star Schema &amp; 16 DAX Measures"]
    F --> G["Power BI Report (PBIR)<br/>4 Executive &amp; Operational Pages"]
```

---

## 5. Data Cleaning & Quality Assessment

Data profiling (`02_data_profiling.sql`) and automated quality checks (`03_data_quality_checks.sql`, `04_data_cleaning.sql`) established:
- **Zero missing values** across inspected critical columns (`date`, `sku`, `price_unit`, `units_sold`, `stock_available`, `delivered_qty`) and no invalid prices (`price_unit <= 0`).
- **Zero duplicate business grain combinations** across `(date, sku, channel, region, pack_type)`.
- **Consistent SKU hierarchy:** Each of the 30 SKUs maps consistently to a single `brand`, `segment`, and `category` (while each SKU appears across all 3 `pack_type` values).
- **Quarantine separation (3 records):** Three records containing negative values in `units_sold`, `stock_available`, and `delivered_qty` were isolated into `transform.fmcg_sales_quarantine` with a descriptive `quarantine_reason`. Rather than being assumed to be confirmed data-entry errors, these records may represent inventory/sales adjustments or synthetic data anomalies and are preserved separately for auditability.
- **Clean layer integrity:** **Zero negative values remain** in `transform.fmcg_sales_clean` (`190,754` verified records).

---

## 6. Star Schema Architecture & Semantic Model

The analytical layer follows a **Star Schema** pattern in `analytics` (`05_data_modeling.sql`, `06_fact_sales.sql`) and is modeled directly in Power BI Desktop (`power_bi/FMCG_Sales_Operations.SemanticModel/`) with 5 active single-direction `Many → One` relationships, hidden technical keys (`11` columns), non-additive numeric summarization overrides (`10` columns set to `None`), Auto Date/Time disabled, and `analytics dim_date` marked as the Date Table on `full_date`.

```mermaid
erDiagram
    dim_date ||--o{ fact_sales : "date_key"
    dim_product ||--o{ fact_sales : "product_key"
    dim_channel ||--o{ fact_sales : "channel_key"
    dim_region ||--o{ fact_sales : "region_key"
    dim_pack_type ||--o{ fact_sales : "pack_type_key"

    fact_sales {
        bigint sales_key PK
        integer date_key FK
        bigint product_key FK
        bigint channel_key FK
        bigint region_key FK
        bigint pack_type_key FK
        numeric price_unit
        smallint promotion_flag
        smallint delivery_days
        integer stock_available
        integer delivered_qty
        integer units_sold
        numeric sales_revenue
    }

    dim_date {
        integer date_key PK
        date full_date
        integer year
        integer quarter
        integer month
        text month_name
        integer week_number
        integer day_of_week
        text day_name
    }

    dim_product {
        bigint product_key PK
        varchar sku
        varchar brand
        varchar segment
        varchar category
    }

    dim_channel {
        bigint channel_key PK
        varchar channel
    }

    dim_region {
        bigint region_key PK
        varchar region
    }

    dim_pack_type {
        bigint pack_type_key PK
        varchar pack_type
    }
```

- **Fact Table:** `analytics.fact_sales` (**190,754** verified records; surrogate primary key `sales_key`)
- **Fact Table Grain:** One row per unique combination of `(date_key, product_key, channel_key, region_key, pack_type_key)`, enforced by constraint `uq_fact_sales_grain`.
- **Calculated Semantic Columns:** `analytics dim_date[Year-Month]` (`Year-Month Key` sorted), `analytics fact_sales[Promotion Status]` (`"Promotion"` vs. `"No Promotion"`).
- **DAX Measures (`_Measures`, 16 verified measures):** `Total Revenue`, `Total Units Sold`, `Total Delivered Qty`, `Sales Records`, `Weighted Avg Selling Price`, `Unweighted Avg Unit Price`, `Active SKUs`, `Avg Delivery Days`, `Avg Stock Available`, `Zero-Stock Observations`, `Zero-Stock Observation Rate`, `Avg Units per Record`, `Promo Revenue`, `Promo Revenue Share %`, `Promo Avg Units per Record`, `Non-Promo Avg Units per Record`.
- **Revenue Calculation:** `sales_revenue = price_unit * units_sold` (currency-neutral numeric scale; does **not** represent profit or gross margin).

---

## 7. SQL Scripts & Analytical Views

### SQL Scripts (`sql/`)

| Script | Role |
|---|---|
| [01_database_setup.sql](sql/01_database_setup.sql) | Creates `staging`, `transform`, `analytics`, and `reporting` schemas plus `staging.raw_fmcg_sales` table for raw CSV import. |
| [02_data_profiling.sql](sql/02_data_profiling.sql) | Profiles row count, date coverage, categorical cardinality, numeric min/max/avg distributions, and promotion flag split. |
| [03_data_quality_checks.sql](sql/03_data_quality_checks.sql) | Audits missing values, negative quantities, duplicate grain combinations, SKU hierarchy consistency, promotion values, and invalid prices. |
| [04_data_cleaning.sql](sql/04_data_cleaning.sql) | Separates negative-quantity anomalies into `transform.fmcg_sales_quarantine`, builds `transform.fmcg_sales_clean`, and reconciles row counts. |
| [05_data_modeling.sql](sql/05_data_modeling.sql) | Builds and validates the 5 Star Schema dimension tables (`dim_date`, `dim_product`, `dim_channel`, `dim_region`, `dim_pack_type`) with primary keys. |
| [06_fact_sales.sql](sql/06_fact_sales.sql) | Builds `analytics.fact_sales`, computes `sales_revenue`, adds `sales_key` PK, 5 foreign keys, and `uq_fact_sales_grain` unique constraint. |
| [07_analytical_views.sql](sql/07_analytical_views.sql) | Creates 5 reusable reporting views in the `reporting` schema on top of the Star Schema. |
| [08_validation.sql](sql/08_validation.sql) | Validates schema inventory, PK/FK constraints, fact table grain uniqueness, view record counts, and overall sales/operational KPI queries. |

### Validated Reporting Views (`reporting`)

| View | Records | Purpose |
|---|---:|---|
| `reporting.vw_monthly_sales` | 36 | Aggregates monthly units sold, revenue, sales record count, and average unit price (`month_date`, `year`, `month`). |
| `reporting.vw_product_performance` | 30 | Summarizes total units sold, revenue, record count, and average unit price per SKU (`sku`, `brand`, `segment`, `category`). |
| `reporting.vw_regional_channel_performance` | 9 | Compares units sold, revenue, record count, and average delivery days across each `(region, channel)` pair. |
| `reporting.vw_promotion_performance` | 2 | Compares `Promotion` vs. `No Promotion` record counts, total/average units sold, revenue, and average unit price. |
| `reporting.vw_operational_performance` | 108 | Tracks monthly regional stock availability, total delivered quantity, units sold, and average delivery duration. |

**How these views support BI validation:** They standardize aggregation logic in PostgreSQL so every Power BI DAX measure in `_Measures` was cross-validated against SQL benchmarks (`19,951,543.35` Total Revenue, `3,799,860` Total Units Sold, `190,754` Sales Records, `25.57%` Promo Revenue Share).

---

## 8. Business Questions

The Star Schema model, DAX measures, and Power BI report answer:
1. How do sales revenue and volume evolve over time (`2022-01-21` through `2024-12-31`)?
2. Which categories, brands, and SKUs contribute most to revenue and unit volume?
3. How do regions, sales channels, and pack types perform across revenue and units sold?
4. How do promoted vs. non-promoted observation records differ descriptively across categories, channels, pack types, and months?
5. How do daily stock snapshots (`Avg Stock Available`), zero-stock observations (`stock_available = 0`), delivered quantities, and delivery lead times vary across categories, regions, and months?

---

## 9. Repository Structure

```text
beverage-fmcg-business-intelligence/
├── _brief/
│   └── report-spec.md                      # Approved 4-page dashboard spec & design contract
├── data/
│   ├── raw/                                # Source FMCG_2022_2024.csv (gitignored)
│   └── processed/                          # Placeholder for processed exports
├── docs/
│   ├── dataset_documentation.md            # Dataset profile & schema notes
│   ├── data_dictionary.md                  # Column-level metadata & definitions
│   └── data_quality_report.md              # Quality audit & remediation rules
├── power_bi/
│   ├── FMCG_Sales_Operations.pbip          # Power BI Project entry file
│   ├── FMCG_Sales_Operations.Report/       # Enhanced PBIR report (4 pages, 72 visuals, custom theme & SVG logo)
│   ├── FMCG_Sales_Operations.SemanticModel/# TMDL Star Schema model, relationships & 16 DAX measures
│   └── dashboard_images/                   # Folder for exported dashboard screenshots
├── reports/                                # Placeholder for executive summary write-ups
├── sql/
│   ├── 01_database_setup.sql               # Schema & staging table DDL
│   ├── 02_data_profiling.sql               # Exploratory profiling queries
│   ├── 03_data_quality_checks.sql          # Null, negative, grain & consistency checks
│   ├── 04_data_cleaning.sql                # Clean & quarantine tables
│   ├── 05_data_modeling.sql                # Dimension tables (dim_*)
│   ├── 06_fact_sales.sql                   # Fact table (fact_sales) & constraints
│   ├── 07_analytical_views.sql             # 5 reporting.* views
│   └── 08_validation.sql                   # End-to-end schema, constraint & view validation
├── README.md
└── .gitignore
```

---

## 10. Power BI Dashboard (`FMCG_Sales_Operations.pbip`)

> **Current Status:** The Power BI semantic model (`FMCG_Sales_Operations.SemanticModel`, `16` verified DAX measures) and the four-page PBIR dashboard (`FMCG_Sales_Operations.Report`, `72` visuals on a `1920 × 1080` canvas) are implemented and pass `powerbi-report-author validate --no-schema` with `0` errors and `0` warnings. Visual previews can be inspected directly by opening `power_bi/FMCG_Sales_Operations.pbip` in Power BI Desktop.

### Report Design & Shared Chrome
- **Theme & Layout:** Light neutral `Executive Analytical` theme (`#F5F6F8` canvas, `#FFFFFF` cards, `#E2E8F0` borders, colorblind-safe accents, `24px` gutters, `32px` margins, `8px` snap grid).
- **Unified Left Sidebar:** Native four-button page navigation (`actionButton`s with `PageNavigation` actions and solid `#0B5394` active-state indicator), page-scoped dropdown slicers, and a bottom-left registered SVG combination logo (`FMCG | BUSINESS INTELLIGENCE | SALES & OPERATIONS ANALYTICS`).

### Four Implemented Report Pages
1. **Executive Overview:** Headline highlighting `19.95M` total revenue (`2022–2024`) and `-1.0%` 2024 YoY stability (`8,348,104.55` vs. `8,436,477.29` in 2023) on `30` active SKUs; 5 KPI cards; monthly revenue trend line chart (`2022-01-21` start & `20 → 30` SKU disclosure); category revenue ranking; separated `Total Revenue by Region` and `Total Units Sold by Region` bar charts; and `Channel × Pack Type` clustered column chart.
2. **Product & Brand Intelligence:** Headline highlighting Yogurt's `41.2%` revenue share (`8.23M` across `11` of `30` active SKUs); 4 product-scope KPI cards; drillable `Brand → SKU` revenue bar chart; SKU price-vs-volume scatter plot (hover tooltips for SKU identification); and full-width SKU portfolio detail table.
3. **Inventory & Distribution:** Operational headline (`3.00` average delivery days, `2.02%` zero-stock observation rate across `3,860` records with `stock_available = 0`); 4 operational KPI cards (`Avg Stock Snapshot / Obs.`, `Zero-Stock Obs. Rate`, `Total Delivered Qty`, `Avg Delivery Days`); monthly average stock snapshot trend; delivery lead time by region & channel; zero-stock observations by category; and chronological monthly/regional summary table.
4. **Promotion & Commercial Analytics:** Strictly descriptive headline (`14.9%` of Sales Records and `25.6%` of revenue on promoted records, non-causal); 4 promotion KPI cards; `Promotion` vs. `No Promotion` observed average units per record by category; monthly promotional revenue share trend; `Channel × Pack Type` matrix (`Promo Revenue Share %` and `Weighted Avg Selling Price`); and promoted vs. non-promoted observation summary table.

---

## 11. Limitations & Analytical Accuracy

- **Public portfolio data:** The dataset is a public Kaggle dataset for portfolio demonstration, not proprietary company data.
- **Currency-neutral estimated revenue:** `sales_revenue` equals `price_unit * units_sold` assuming `price_unit` is the unit selling price; no currency symbol is assumed.
- **No profit or margin metrics:** Cost of goods sold (COGS) and unit cost are absent from the dataset, so profit and gross margin cannot be calculated.
- **Observations vs. transactions:** `Sales Records` (`COUNTROWS(fact_sales)`) represents daily business-grain observations, not individual customer checkout transactions.
- **Stock snapshots & zero-stock observations:** `stock_available` is a daily stock snapshot (averaged per observation, never summed across dates), and `Zero-Stock Observations` counts `stock_available = 0` records without implying confirmed retail stockouts.
- **Descriptive promotion comparisons:** `promotion_flag` indicates promoted vs. non-promoted observations without discount depth or campaign metadata; comparisons are strictly descriptive and non-causal.
- **Staggered timeline caveat:** Data begins on `2022-01-21` (partial January 2022) and 10 of the 30 SKUs launch between January and May 2023 (`20` active SKUs in 2022 → `30` in 2023–2024), affecting 2023 vs. 2022 year-over-year comparisons.

---

## 12. Progress Log & Future Improvements

| Phase | Milestone | Status | Notes |
|---|---|---|---|
| Phase 1 | Dataset inspection & repository setup | Completed | Inspected 190,757 raw rows; created repo structure and `docs/`. |
| Phase 2 | PostgreSQL ETL, Star Schema, Views & Validation | Completed | Implemented `sql/01`–`08` across `staging`, `transform`, `analytics`, and `reporting`. |
| Phase 3 | Power BI Semantic Model (`PBIP` / `TMDL` / `DAX`) | Completed | Built `.pbip` Star Schema, 16 verified `_Measures`, Date Table, sorting, and SQL parity reconciliation. |
| Phase 4 | Four-Page `PBIR` Dashboard, Logo & Repo Cleanup | Completed | Authored 4 pages (72 visuals), custom theme, registered SVG combination logo, PBIR validation (`0` errors), and `.gitignore` audit. |

### Future Improvements
- Capture and add rendered page screenshots into `power_bi/dashboard_images/` from Power BI Desktop.
- Add `reports/executive_summary.md` synthesizing key commercial and operational findings.
- Add like-for-like YoY SQL views controlling for staggered 2023 SKU launches.

---

## 13. Quick Start (Local Setup)

1. Clone this repository and place the Kaggle dataset (`FMCG_2022_2024.csv`) into `data/raw/`.
2. Create a PostgreSQL database named `fmcg_business_intelligence`.
3. Execute `sql/01_database_setup.sql` in pgAdmin 4 (or `psql`) and import `FMCG_2022_2024.csv` into `staging.raw_fmcg_sales` (`CSV`, `Header: ON`, `Delimiter: ,`).
4. Run `sql/02_data_profiling.sql` through `sql/08_validation.sql` in numerical order.
5. Open [power_bi/FMCG_Sales_Operations.pbip](power_bi/FMCG_Sales_Operations.pbip) in Power BI Desktop (update PostgreSQL server/database credentials when prompted and refresh the Import tables).

---

## 14. Author

- **GitHub:** [@kavinhibrizy](https://github.com/kavinhibrizy)
- **Repository:** [beverage-fmcg-business-intelligence](https://github.com/kavinhibrizy/beverage-fmcg-business-intelligence)
