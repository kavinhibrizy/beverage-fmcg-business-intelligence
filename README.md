# FMCG Business Intelligence & Analytics System

End-to-end Business Intelligence project built with **PostgreSQL**, **SQL**, **Power BI Desktop**, and **GitHub**, simulating enterprise commercial, product, inventory, distribution, and promotion analytics for a large FMCG/beverage distribution business.

> **Disclaimer:** This project is inspired by enterprise beverage & FMCG distribution models (such as Coca-Cola Europacific Partners), but uses the public Kaggle dataset *FMCG Daily Sales Data 2022–2024* and does **not** contain or represent any proprietary company data.

---

## Repository Structure

```text
beverage-fmcg-business-intelligence/
├── data/
│   ├── raw/                  # Original unmodified CSV (gitignored)
│   └── processed/            # Cleaned exports if needed
├── sql/                      # Progressive PostgreSQL scripts (setup -> views)
├── power_bi/                 # Power BI workbook, DAX docs, and screenshots
│   └── dashboard_images/
├── docs/                     # Requirements, data docs, modeling, and insights
├── reports/                  # Executive summary report
├── README.md
└── .gitignore
```

---

## 14-Day Execution Progress Log

| Day | Milestone | Status | Notes |
|---|---|---|---|
| Day 1 | Dataset inspection & environment setup | Completed | Inspected `FMCG_2022_2024.csv` (190,757 rows, 14 columns), documented schema, quality issues, and architecture in [docs/dataset_documentation.md](docs/dataset_documentation.md). |
| Day 2 | PostgreSQL database creation & CSV import | Pending | Create `fmcg_business_intelligence`, `staging` layer, and import raw CSV. |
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
