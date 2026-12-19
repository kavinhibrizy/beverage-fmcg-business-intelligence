# Report Spec

## Report identity
- Report name: FMCG Business Intelligence — Sales & Operations Analytics
- Semantic model: Power BI Desktop local Import model (`analytics` Star Schema on PostgreSQL `fmcg_business_intelligence`, port `60221`, database `07d40150-dbba-4f15-a14a-c9ddc7624d49`)
- Audience: Executive leadership, commercial analysts, and supply/operations managers (inferred from the four planned page domains: executive, product/brand, inventory/distribution, and promotion/commercial)
- Primary purpose: Track revenue and unit volume performance, diagnose product/brand/SKU mix, monitor daily stock snapshots and delivery lead times, and evaluate descriptive promotion associations across 2022–2024
- Delivery target: Local Power BI Project (`.pbip` / PBIR) only — **no publishing to Microsoft Fabric**

## Semantic model binding
- Entry mode: `Local Model` (currently open unsaved in Power BI Desktop; must be saved via **File → Save as → Power BI project (`*.pbip`)** before PBIR authoring)
- Workspace name: N/A (local-only; no Fabric publishing)
- Workspace ID: N/A
- Model name: `Model` (target `.SemanticModel` folder after Save As, e.g., `power_bi/FMCG_Sales_Operations.SemanticModel`)
- Model ID: N/A (local AS database ID: `07d40150-dbba-4f15-a14a-c9ddc7624d49`)
- connectionString: `byPath ../FMCG_Sales_Operations.SemanticModel` (planned relative path once saved to `power_bi/FMCG_Sales_Operations.pbip`; live inspection endpoint currently `data source=localhost:60221;Application Name=MCP-PBIModeling`)

## Dependency status (Round 0)
- Semantic model: Available via `powerbi-modeling-mcp` (`--readonly`) on `localhost:60221` (MSMDSRV PID `18932`, compatibility level `1606`). Contains `6` `analytics *` tables (`190,754` fact rows, `1,096` consecutive dates `2022-01-01`–`2024-12-31`), `5` `reporting vw_*` views, `3` auto-date tables, `7` relationships (`5` active Star Schema `Many → One`, `OneDirection`), and `0` explicit DAX measures.
- PBIP/PBIR: **Blocker for Authoring** — `power_bi/` currently contains only `dashboard_images/.gitkeep` (no `.pbip`, `.Report/`, or `.SemanticModel/` on disk yet). Save As `.pbip` with PBIR enabled is required before exiting Planning Mode.
- Desktop preview: `powerbi-desktop` v`1.1.0` installed; `powerbi-desktop status` detected PBIDesktop PID `6456` but returned `BRIDGE_UNAVAILABLE` (`connect EPERM \\.\pipe\pbi-desktop-bridge-6456`). Must be verified outside the sandbox and with **Enable external tool access to Power BI Desktop through secure local APIs** enabled in Power BI Desktop Options.
- Modeling MCP: Connected in `--readonly` mode (preserved read-only as requested).
- Report-authoring skill: `.agents/skills/powerbi-report-cli/` v`1.0.5` installed; `powerbi-report-author` v`0.5.0` CLI installed.
- Fabric publishing: Explicitly excluded (`local only`).
- Node generator: Node.js `v22.21.0` / npm `10.9.4` available.

## User decisions and constraints
- Scope: Full 4-page greenfield report (`Executive Overview`, `Product & Brand Intelligence`, `Inventory & Distribution`, `Promotion & Commercial Analytics`)
- Page count: `4`
- Interactivity: Primary navigation model = `page_navigator` placed consistently in the left `rail` region of all 4 pages; dropdown slicers (searchable where high-cardinality: `brand` / `segment`); no drillthrough or bookmark pages requested in first build.
- Design direction: Conservative, accessible executive-analytical baseline (`1920 × 1080` FHD canvas, `32px` margin, `24px` gutter, `8px` snap grid). Prioritize readability, generous spacing, and visual hierarchy over forcing 0% empty grid occupancy.
- Publishing: Local PBIP only; do not publish to Microsoft Fabric.
- Tooling: `powerbi-report-cli` + `powerbi-report-author` + `powerbi-desktop` (for authoring phase after approval); `powerbi-modeling-mcp` remains `--readonly`.
- Model edit permissions: **Read-only via MCP.** Model preparation (DAX measures, hiding 11 technical keys, fixing `summarizeBy` on 10 columns, sort-by columns, `Promotion Status` column, disabling Auto Date/Time, removing redundant `reporting vw_*` tables after parity check) must be performed manually in Power BI Desktop (or via authorized TMDL edits after Save As `.pbip`).
- Accessibility: WCAG AA minimum contrast on every text/background pair; avoid red-on-red or color-only encoding; alt text on every chart/visual; sortable labels for months (`month_name` sorted by `month`) and weekdays (`day_name` sorted by `day_of_week`).
- Data caveats & analytical definitions:
  - **Revenue:** `price_unit * units_sold` (pre-computed in PostgreSQL as `analytics fact_sales[sales_revenue]`).
  - **Currency formatting:** Numeric formatting **without a currency symbol** (`#,##0.00` / `0.00M`) because the dataset does not establish a currency. Do not assume IDR, USD, PLN, or any currency symbol.
  - **No COGS, cost, profit, or margin data:** Profit and margin KPIs are strictly excluded.
  - **`Sales Records`:** Defined as `COUNTROWS('analytics fact_sales')`—the count of fact table observation rows (`date × sku × channel × region × pack_type`), **never transactions**.
  - **`Avg Stock Available`:** Explicitly defined and labeled as the **average stock snapshot per observation** (`AVERAGE('analytics fact_sales'[stock_available])`). Never sum `stock_available` across dates.
  - **`Zero-Stock Observation Rate`:** Defined as the percentage of fact records where `stock_available = 0` (`3,860 / 190,754 = 2.02%` overall). **Do not describe it as a confirmed stockout rate.**
  - **`Active SKUs`:** Defined as distinct SKUs with **positive `units_sold`** (`units_sold > 0`) under the current filter context.
  - **Descriptive promotion disclaimer:** All promotion comparisons are **strictly descriptive, not causal**. Do not claim or imply causal impact, uplift, or effectiveness; present differences as observed associations across promoted vs. non-promoted records.
  - **Weighted average selling price:** `DIVIDE([Total Revenue], [Total Units Sold])` (`5.2506` overall), distinct from unweighted `AVERAGE(price_unit)` (`5.2520`).
  - **Verified partial 2022 coverage & 20→30 SKU expansion:** Verified directly on `analytics fact_sales`—`2022` begins `2022-01-21` with `20` active SKUs (`29,248` sales records, `3,166,961.51` revenue), expanding to `30` active SKUs in `2023` (`77,547` sales records, `8,436,477.29` revenue) and `30` active SKUs in `2024` (`83,959` sales records, `8,348,104.55` revenue). All YoY visuals comparing 2023 vs. 2022 must carry this caveat.
  - **3 negative-value records quarantined** in PostgreSQL (`transform.fmcg_sales_quarantine`); excluded from `analytics.fact_sales`.

## Narrative
- Core story: Across 2022–2024 (`190,754` sales records), the portfolio generated `19.95M` in revenue (`3.80M` units sold), stabilizing in 2024 at `8.35M` (`-1.0%` YoY vs. `8.44M` in 2023 on a comparable 30-SKU base). Yogurt accounts for `41.2%` of revenue (`8.23M`), geographic and channel/pack distributions are evenly balanced, delivery averages `3.00` days with `3,860` zero-stock observations (`2.02%` zero-stock observation rate), and promoted records (`14.9%` of sales records) account for `25.6%` of revenue with `34.06` vs. `17.44` observed average units per record (descriptive association only, non-causal).
- Audience promise: Move from headline commercial health → product/brand/SKU positioning → operational stock snapshot & delivery monitoring → descriptive promotional mix across four consistent, cross-filterable pages.
- Key questions answered:
  1. How are revenue, unit volume, weighted average selling price, and delivery lead time trending across 2022–2024?
  2. Which categories, brands, segments, and SKUs account for revenue vs. price/volume positioning?
  3. Where do lower average stock snapshots, `stock_available = 0` observations, and slower delivery lead times occur across months, regions, channels, and categories?
  4. How do promoted vs. non-promoted observation records compare descriptively across categories, channels, pack types, and time?

## Design identity
- Tone: Executive Analytical — crisp light neutral canvas (`#F5F6F8`), white elevated visual cards with subtle `#E2E8F0` borders, restrained slate typography, and high-contrast colorblind-safe accents.
- Signature: Left-rail unified navigation and slicers paired with full-width insight headlines, tabular-numeral KPI strip, and strict `measure_match` color continuity across all 4 pages.
- Brownfield delta: Greenfield report (`no prior report pages exist`; current model contains raw reporting views alongside loaded `analytics *` Star Schema).

## Page plan
1. `Executive Overview`
   - Archetype: `Executive`
   - Layout variant: `A` — Left navigation/filter rail + 5-card KPI strip + 60/40 trend/category hero row + balanced 50/50 region and channel/pack comparison row.
   - Purpose: Give leadership an immediate commercial health readout across revenue, units, weighted price, sales record volume, and delivery lead time.
   - Visuals: Page title textbox, `page_navigator` + 3 dropdown slicers (`year`, `region`, `channel`) in `rail`, 5 KPI cards in `kpis`, Monthly Revenue `lineChart` (`trend`), Revenue by Category `barChart` (`category_mix`), Revenue & Units by Region `clusteredBarChart` (`region_perf`), Revenue by Channel & Pack Type `clusteredColumnChart` (`channel_pack`).
   - Fields/measures: `_Measures[Total Revenue]`, `_Measures[Total Units Sold]`, `_Measures[Weighted Avg Selling Price]`, `_Measures[Sales Records]`, `_Measures[Avg Delivery Days]`, `analytics dim_date[year]`, `analytics dim_date[Year-Month]`, `analytics dim_product[category]`, `analytics dim_region[region]`, `analytics dim_channel[channel]`, `analytics dim_pack_type[pack_type]`.
   - Slicers/interactions: `year`, `region`, `channel` dropdowns in left rail; cross-filtering enabled across sibling visuals (`Filter` default).

2. `Product & Brand Intelligence`
   - Archetype: `Analytical`
   - Layout variant: `B` — Left navigation/filter rail + 4-card KPI strip + dual 50/50 brand ranking & SKU price-volume scatter + full-width bottom SKU detail table.
   - Purpose: Examine revenue and volume concentration across categories, segments, brands, and SKUs while avoiding the invalid assumption that brands belong strictly to one segment (8 of 14 brands span multiple segments).
   - Visuals: Page title textbox, `page_navigator` + 4 slicers (`year`, `category`, searchable `brand`, searchable `segment`) in `rail`, 4 KPI cards (`kpis`), Revenue by Brand (drillable to `sku`) `barChart` (`hero`), SKU Weighted Avg Selling Price vs. Units Sold `scatterChart` (`price_volume`), full-width SKU Performance `tableEx` (`detail`).
   - Fields/measures: `_Measures[Total Revenue]`, `_Measures[Total Units Sold]`, `_Measures[Weighted Avg Selling Price]`, `_Measures[Active SKUs]`, `_Measures[Sales Records]`, `analytics dim_product[category]`, `analytics dim_product[brand]`, `analytics dim_product[segment]`, `analytics dim_product[sku]`, `analytics dim_date[year]`.
   - Slicers/interactions: Searchable dropdowns for `brand` (`14` values) and `segment` (`13` values); standard dropdowns for `year` and `category`.

3. `Inventory & Distribution`
   - Archetype: `Operational`
   - Layout variant: `C` — Left navigation/filter rail + 4-card operational KPI strip + balanced 2×2 grid of snapshot stock trend, delivery lead-time comparison, zero-stock observation chart, and operational table.
   - Purpose: Monitor average stock snapshot per observation, zero-stock observation counts/rates (`stock_available = 0`, not a confirmed stockout rate), delivered quantities, and delivery lead times across regions, channels, pack types, and months—without ever summing `stock_available`.
   - Visuals: Page title textbox, `page_navigator` + 4 slicers (`year`, `region`, `channel`, `pack_type`) in `rail`, 4 KPI cards (`kpis`), Monthly Avg Stock Snapshot per Observation `lineChart` (`tl`), Avg Delivery Days by Region & Channel `clusteredBarChart` (`tr`), Zero-Stock Observations by Category `barChart` (`bl`), Regional & Monthly Operations `tableEx` (`br`).
   - Fields/measures: `_Measures[Avg Stock Available]`, `_Measures[Zero-Stock Observations]`, `_Measures[Zero-Stock Observation Rate]`, `_Measures[Total Delivered Qty]`, `_Measures[Total Units Sold]`, `_Measures[Avg Delivery Days]`, `analytics dim_date[year]`, `analytics dim_date[month_name]`, `analytics dim_date[Year-Month]`, `analytics dim_region[region]`, `analytics dim_channel[channel]`, `analytics dim_pack_type[pack_type]`, `analytics dim_product[category]`.
   - Slicers/interactions: Standard dropdowns for `year`, `region`, `channel`, `pack_type` in left rail.

4. `Promotion & Commercial Analytics`
   - Archetype: `Comparative`
   - Layout variant: `A` — Left navigation/filter rail + 4-card promo KPI strip + 50/50 descriptive promo comparison & monthly promo share trend + 50/50 Channel×Pack matrix & compact promo summary table with non-causal footnote.
   - Purpose: Compare promoted vs. non-promoted observation records descriptively (non-causal) across revenue share, observed average units per observation, and weighted average selling price by category, channel, pack type, and month.
   - Visuals: Page title textbox (explicitly labeled descriptive, non-causal), `page_navigator` + 4 slicers (`year`, `category`, `channel`, `pack_type`) in `rail`, 4 KPI cards (`kpis`), Observed Avg Units/Record: Promo vs. Non-Promo by Category `clusteredColumnChart` (`promo_comparison`), Monthly Promo Revenue Share % `lineChart` (`promo_trend`), Channel × Pack Type Promo Revenue Share % & Weighted Avg Price `matrix` (`pack_channel_matrix`), Promotional Summary `tableEx` (`promo_detail`) with breathing room rather than stretched empty rows.
   - Fields/measures: `_Measures[Promo Revenue]`, `_Measures[Promo Revenue Share %]`, `_Measures[Promo Avg Units per Record]`, `_Measures[Non-Promo Avg Units per Record]`, `_Measures[Sales Records]`, `_Measures[Total Units Sold]`, `_Measures[Total Revenue]`, `_Measures[Weighted Avg Selling Price]`, `_Measures[Avg Units per Record]`, `analytics fact_sales[Promotion Status]`, `analytics dim_product[category]`, `analytics dim_channel[channel]`, `analytics dim_pack_type[pack_type]`, `analytics dim_date[year]`, `analytics dim_date[Year-Month]`.
   - Slicers/interactions: Standard dropdowns for `year`, `category`, `channel`, `pack_type` in left rail.

## Design system summary
- Theme name + base palette: `FMCG Executive Analytical` based on `references/design/assets/base.json` adapted to `#F5F6F8` canvas, `#FFFFFF` card surfaces, `#1E293B` primary text, `#475569` secondary text, `#E2E8F0` borders.
- Color semantics: `Total Revenue` = `#0B5394`, `Total Units Sold` = `#008080`, `Total Delivered Qty` = `#3D5A80`, `Sales Records` = `#5C677D`, `Weighted Avg Selling Price` = `#D97706`, `Active SKUs` = `#4338CA`, `Avg Stock Available` = `#2E7D32`, `Zero-Stock Observations` / `Zero-Stock Observation Rate` = `#B45309`, `Avg Delivery Days` = `#6D4C41`, `Promo Revenue` / `Promo Revenue Share %` / `Promo Avg Units per Record` = `#C2410C`.
- Typography pairing: `Segoe UI Semibold` (insight headlines, KPI values, section headers) + `Segoe UI` (axis labels, table cells, footnotes, slicers).
- Layout pattern: `1920 × 1080` FHD, `32px` margin, `24px` gutter, `8px` snap grid, `12 × 12` grid with reserved 1-row `header` (`[1, 1, 13, 2]`) and 2-col left `rail` (`[1, 2, 3, 13]`) leaving `10 × 11 = 110` content cells. Visual hierarchy, clean spacing, and readable chart proportions take precedence over forcing 0% empty grid occupancy.
- Accessibility commitments: WCAG AA contrast ≥ 4.5:1 for normal text and ≥ 3:1 for large text/UI components; colorblind-safe palette (no red-on-red or red/green pairs); alt text on every visual.

## Model requirements
- **Existing measures (`0`):** None exist in the semantic model yet.
- **New measures required in dedicated `_Measures` table (must be created manually in Power BI Desktop or via authorized TMDL edits after Save As `.pbip`, because `powerbi-modeling-mcp` remains `--readonly`):**
  - `Total Revenue` = `SUM('analytics fact_sales'[sales_revenue])` (`#,##0.00` — currency-neutral numeric format)
  - `Total Units Sold` = `SUM('analytics fact_sales'[units_sold])` (`#,##0`)
  - `Total Delivered Qty` = `SUM('analytics fact_sales'[delivered_qty])` (`#,##0`)
  - `Sales Records` = `COUNTROWS('analytics fact_sales')` (`#,##0`) — count of fact table observations, never transactions
  - `Weighted Avg Selling Price` = `DIVIDE([Total Revenue], [Total Units Sold])` (`#,##0.00` — currency-neutral numeric format)
  - `Unweighted Avg Unit Price` = `AVERAGE('analytics fact_sales'[price_unit])` (`#,##0.00` — SQL view reconciliation parity)
  - `Active SKUs` = `CALCULATE(DISTINCTCOUNT('analytics fact_sales'[product_key]), 'analytics fact_sales'[units_sold] > 0)` (`#,##0` — counts `fact_sales[product_key]` with positive `units_sold` so single-direction Star Schema filters like `dim_date[year]` apply properly)
  - `Avg Delivery Days` = `AVERAGE('analytics fact_sales'[delivery_days])` (`0.00`)
  - `Avg Stock Available` = `AVERAGE('analytics fact_sales'[stock_available])` (`#,##0.0`) — average stock snapshot per observation; never sum across dates
  - `Zero-Stock Observations` = `CALCULATE(COUNTROWS('analytics fact_sales'), 'analytics fact_sales'[stock_available] = 0)` (`#,##0`) — observations with `stock_available = 0`, not confirmed stockouts
  - `Zero-Stock Observation Rate` = `DIVIDE([Zero-Stock Observations], [Sales Records])` (`0.0%`) — percentage of fact records where `stock_available = 0`, not a confirmed stockout rate
  - `Avg Units per Record` = `AVERAGE('analytics fact_sales'[units_sold])` (`0.00`)
  - `Promo Revenue` = `CALCULATE([Total Revenue], 'analytics fact_sales'[promotion_flag] = 1)` (`#,##0.00` — currency-neutral numeric format)
  - `Promo Revenue Share %` = `DIVIDE([Promo Revenue], [Total Revenue])` (`0.0%`)
  - `Promo Avg Units per Record` = `CALCULATE([Avg Units per Record], 'analytics fact_sales'[promotion_flag] = 1)` (`0.00`)
  - `Non-Promo Avg Units per Record` = `CALCULATE([Avg Units per Record], 'analytics fact_sales'[promotion_flag] = 0)` (`0.00`)
- **New calculated columns required:**
  - `analytics fact_sales[Promotion Status]` = `IF('analytics fact_sales'[promotion_flag] = 1, "Promotion", "No Promotion")`
  - `analytics dim_date[Year-Month]` = `FORMAT('analytics dim_date'[full_date], "YYYY-MM")` (for smooth 36-month `lineChart` axes, sorted naturally or by `year * 100 + month`)
- **Relationship, metadata & sort requirements (currently pending in live model):**
  - Hide `11` technical key columns (`fact_sales`: `sales_key`, `date_key`, `product_key`, `channel_key`, `region_key`, `pack_type_key`; dimensions: `date_key`, `product_key`, `channel_key`, `region_key`, `pack_type_key`).
  - Set `summarizeBy = None` on `10` columns currently set to `Sum` (`fact_sales`: `sales_key`, `price_unit`, `promotion_flag`, `delivery_days`, `stock_available`; `dim_date`: `year`, `quarter`, `month`, `week_number`, `day_of_week`).
  - Keep `summarizeBy = Sum` on `units_sold`, `delivered_qty`, and `sales_revenue`.
  - Set `Sort By Column`: `analytics dim_date[month_name]` → `month`; `analytics dim_date[day_name]` → `day_of_week`.
  - Mark `analytics dim_date` as Date Table on `full_date` (`1,096` consecutive dates verified `2022-01-01` to `2024-12-31`) and disable Auto Date/Time to eliminate the 3 auto-generated hidden date tables.
  - Set `discourageImplicitMeasures = true` after creating `_Measures`.
  - Retain the `5` active `Many → One`, `OneDirection` Star Schema relationships as-is.
  - Keep the `5` `reporting vw_*` tables untouched until final parity validation against Star Schema DAX measures is signed off.

## Canonical design contract

```yaml
Design Brief:
  generated_by: powerbi-report-cli
  contract_version: 1
  mode: greenfield
  design_identity:
    tone: "Executive Analytical — clean light neutral canvas (#F5F6F8), white elevated cards with subtle #E2E8F0 borders, restrained slate chrome, and high-contrast accessible accents"
    signature: "Unified left-rail navigation and slicers paired with full-width insight headlines, tabular-numeral KPI strip, and strict measure_match color continuity across all four pages"
  archetype: Executive
  navigation_model: page_navigator
  color_map:
    - measure: "_Measures[Total Revenue]"
      color: "#0B5394"
      tint: "#E6F0FA"
    - measure: "_Measures[Total Units Sold]"
      color: "#008080"
      tint: "#E0F2F1"
    - measure: "_Measures[Total Delivered Qty]"
      color: "#3D5A80"
      tint: "#E8EEF5"
    - measure: "_Measures[Sales Records]"
      color: "#5C677D"
      tint: "#ECEEF2"
    - measure: "_Measures[Weighted Avg Selling Price]"
      color: "#D97706"
      tint: "#FEF3C7"
    - measure: "_Measures[Active SKUs]"
      color: "#4338CA"
      tint: "#E0E7FF"
    - measure: "_Measures[Avg Stock Available]"
      color: "#2E7D32"
      tint: "#E8F5E9"
    - measure: "_Measures[Zero-Stock Observations]"
      color: "#B45309"
      tint: "#FEF3C7"
    - measure: "_Measures[Zero-Stock Observation Rate]"
      color: "#B45309"
      tint: "#FEF3C7"
    - measure: "_Measures[Avg Delivery Days]"
      color: "#6D4C41"
      tint: "#EFEBE9"
    - measure: "_Measures[Promo Revenue]"
      color: "#C2410C"
      tint: "#FFEDD5"
    - measure: "_Measures[Promo Revenue Share %]"
      color: "#C2410C"
      tint: "#FFEDD5"
    - measure: "_Measures[Promo Avg Units per Record]"
      color: "#C2410C"
      tint: "#FFEDD5"
    - measure: "_Measures[Non-Promo Avg Units per Record]"
      color: "#5C677D"
      tint: "#ECEEF2"
    - measure: "_Measures[Avg Units per Record]"
      color: "#008080"
      tint: "#E0F2F1"
  pages:
    - name: "Executive Overview"
      role: landing
      archetype: Executive
      layout_variant: A
      variant_rationale: "Leadership needs headline KPIs above a wide monthly revenue trend (highlighting the verified 2022 partial coverage and 20->30 SKU expansion), paired with category, region, and channel/pack breakdowns."
      navigation:
        - element: page_navigator
          action: PageNavigation
          target: "Executive Overview | Product & Brand Intelligence | Inventory & Distribution | Promotion & Commercial Analytics"
          label: "Report Navigation"
      page_background: "#F5F6F8"
      layout_summary: "Full-width insight header, left rail for page navigator and 3 global slicers, 5-card KPI strip, 60/40 trend and category row, and 50/50 region and channel/pack row."
      layout_contract:
        canvas:
          width: 1920
          height: 1080
          margin: 32
          gutter: 24
          snap: 8
        grid:
          columns: 12
          rows: 12
          regions:
            header: [1, 1, 13, 2]
            rail: [1, 2, 3, 13]
            kpis: [3, 2, 13, 4]
            trend: [3, 4, 9, 9]
            category_mix: [9, 4, 13, 9]
            region_perf: [3, 9, 8, 13]
            channel_pack: [8, 9, 13, 13]
        placements:
          - id: page_title
            region: header
            kind: textbox
            text: "Revenue Reached 19.95M (2022–2024); 2024 Held at -1.0% YoY on 30 Active SKUs"
            purpose: "Summarize overall commercial performance and 2024 stability before charts (numeric values without currency symbol)."
          - id: nav_menu
            region: rail
            kind: pageNavigator
            slot: 1
            of: 4
            purpose: "Consistent primary navigation across all four report pages."
          - id: exec_year_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_date[year]"
            slicer_type: dropdown
            slot: 2
            of: 4
          - id: exec_region_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_region[region]"
            slicer_type: dropdown
            slot: 3
            of: 4
          - id: exec_channel_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_channel[channel]"
            slicer_type: dropdown
            slot: 4
            of: 4
          - id: kpi_total_revenue
            region: kpis
            kind: cardVisual
            purpose: "What is total revenue (price_unit * units_sold)?"
            field_bindings: "_Measures[Total Revenue]"
            color_strategy: measure_match
            insight_basis: "Sum of sales_revenue formatted without currency symbol; no profit/COGS data available."
            slot: 1
            of: 5
          - id: kpi_total_units
            region: kpis
            kind: cardVisual
            purpose: "How many total units were sold?"
            field_bindings: "_Measures[Total Units Sold]"
            color_strategy: measure_match
            slot: 2
            of: 5
          - id: kpi_weighted_price
            region: kpis
            kind: cardVisual
            purpose: "What is the volume-weighted average selling price?"
            field_bindings: "_Measures[Weighted Avg Selling Price]"
            color_strategy: measure_match
            insight_basis: "Total Revenue / Total Units Sold formatted without currency symbol."
            slot: 3
            of: 5
          - id: kpi_sales_records
            region: kpis
            kind: cardVisual
            purpose: "How many fact table observation rows (Sales Records) are in scope?"
            field_bindings: "_Measures[Sales Records]"
            color_strategy: measure_match
            insight_basis: "COUNTROWS(fact_sales); fact observations only, never transactions."
            slot: 4
            of: 5
          - id: kpi_avg_delivery_days
            region: kpis
            kind: cardVisual
            purpose: "What is the average delivery lead time in days?"
            field_bindings: "_Measures[Avg Delivery Days]"
            color_strategy: measure_match
            slot: 5
            of: 5
          - id: monthly_revenue_trend
            region: trend
            kind: lineChart
            purpose: "How has monthly revenue trended from Jan 2022 to Dec 2024 (verified caveat: 2022 starts 2022-01-21 with 20 active SKUs, expanding to 30 active SKUs in 2023 and 2024)?"
            field_bindings: { Category: "analytics dim_date[Year-Month]", Y: "_Measures[Total Revenue]" }
            sort_policy: natural_order
            color_strategy: measure_match
          - id: revenue_by_category
            region: category_mix
            kind: barChart
            purpose: "Which product categories account for the highest revenue?"
            field_bindings: { Category: "analytics dim_product[category]", Y: "_Measures[Total Revenue]" }
            sort_policy: value_desc
            color_strategy: gradient
          - id: revenue_by_region
            region: region_perf
            kind: clusteredBarChart
            purpose: "How do revenue and unit volume compare across regions?"
            field_bindings: { Category: "analytics dim_region[region]", Y: ["_Measures[Total Revenue]", "_Measures[Total Units Sold]"] }
            sort_policy: value_desc
            color_strategy: measure_match
          - id: revenue_by_channel_pack
            region: channel_pack
            kind: clusteredColumnChart
            purpose: "How is revenue distributed across sales channels and pack types?"
            field_bindings: { Category: "analytics dim_channel[channel]", Series: "analytics dim_pack_type[pack_type]", Y: "_Measures[Total Revenue]" }
            sort_policy: value_desc
            color_strategy: unique
        space_audit:
          content_cell_count: 110
          placed_cell_count: 110
          empty_cell_pct: 0
          unplaced_regions: []
          largest_region:
            name: trend
            pct_of_content: 27
          balance_rationale: "Prioritizes visual hierarchy and 24px inter-visual spacing: 2-row KPI strip (18%), 60/40 upper analytical band giving 36 monthly points generous width (27%), and 4-row lower regional/channel panels (18% each)."

    - name: "Product & Brand Intelligence"
      role: detail
      archetype: Analytical
      layout_variant: B
      variant_rationale: "Multi-level portfolio analysis (5 categories, 13 segments, 14 brands, 30 SKUs) pairs brand ranking and price-vs-volume positioning above a full-width SKU detail table."
      navigation:
        - element: page_navigator
          action: PageNavigation
          target: "Executive Overview | Product & Brand Intelligence | Inventory & Distribution | Promotion & Commercial Analytics"
          label: "Report Navigation"
      page_background: "#F5F6F8"
      layout_summary: "Insight header, left rail with navigator and 4 product/year slicers, 4-card KPI strip, balanced 50/50 brand bar and SKU scatter row, and full-width bottom SKU performance table."
      layout_contract:
        canvas:
          width: 1920
          height: 1080
          margin: 32
          gutter: 24
          snap: 8
        grid:
          columns: 12
          rows: 12
          regions:
            header: [1, 1, 13, 2]
            rail: [1, 2, 3, 13]
            kpis: [3, 2, 13, 4]
            hero: [3, 4, 8, 9]
            price_volume: [8, 4, 13, 9]
            detail: [3, 9, 13, 13]
        placements:
          - id: page_title
            region: header
            kind: textbox
            text: "Yogurt Accounts for 41.2% of Revenue (8.23M Across 11 of 30 Active SKUs)"
            purpose: "Highlight category concentration before brand and SKU diagnostics."
          - id: nav_menu
            region: rail
            kind: pageNavigator
            slot: 1
            of: 5
          - id: prod_year_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_date[year]"
            slicer_type: dropdown
            slot: 2
            of: 5
          - id: prod_category_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_product[category]"
            slicer_type: dropdown
            slot: 3
            of: 5
          - id: prod_brand_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_product[brand]"
            slicer_type: dropdown
            slot: 4
            of: 5
          - id: prod_segment_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_product[segment]"
            slicer_type: dropdown
            slot: 5
            of: 5
          - id: prod_kpi_revenue
            region: kpis
            kind: cardVisual
            purpose: "Total revenue for selected product scope (no currency symbol)."
            field_bindings: "_Measures[Total Revenue]"
            color_strategy: measure_match
            slot: 1
            of: 4
          - id: prod_kpi_units
            region: kpis
            kind: cardVisual
            purpose: "Total units sold for selected product scope."
            field_bindings: "_Measures[Total Units Sold]"
            color_strategy: measure_match
            slot: 2
            of: 4
          - id: prod_kpi_price
            region: kpis
            kind: cardVisual
            purpose: "Volume-weighted average selling price for selected product scope (no currency symbol)."
            field_bindings: "_Measures[Weighted Avg Selling Price]"
            color_strategy: measure_match
            slot: 3
            of: 4
          - id: prod_kpi_active_skus
            region: kpis
            kind: cardVisual
            purpose: "Distinct SKUs with positive units_sold under the current filter context."
            field_bindings: "_Measures[Active SKUs]"
            color_strategy: measure_match
            insight_basis: "CALCULATE(DISTINCTCOUNT(fact_sales[product_key]), fact_sales[units_sold] > 0)."
            slot: 4
            of: 4
          - id: brand_revenue_ranking
            region: hero
            kind: barChart
            purpose: "Which brands account for the largest share of revenue (drillable to SKU)?"
            field_bindings: { Category: ["analytics dim_product[brand]", "analytics dim_product[sku]"], Y: "_Measures[Total Revenue]" }
            sort_policy: value_desc
            color_strategy: gradient
          - id: sku_price_volume_scatter
            region: price_volume
            kind: scatterChart
            purpose: "How do SKUs position on weighted average selling price versus total units sold?"
            field_bindings: { Details: "analytics dim_product[sku]", Legend: "analytics dim_product[category]", X: "_Measures[Weighted Avg Selling Price]", Y: "_Measures[Total Units Sold]", Size: "_Measures[Total Revenue]" }
            color_strategy: unique
          - id: sku_detail_table
            region: detail
            kind: tableEx
            purpose: "Detailed SKU-level revenue, volume, weighted price, and Sales Records for review."
            field_bindings: ["analytics dim_product[sku]", "analytics dim_product[brand]", "analytics dim_product[segment]", "analytics dim_product[category]", "_Measures[Total Revenue]", "_Measures[Total Units Sold]", "_Measures[Weighted Avg Selling Price]", "_Measures[Sales Records]"]
            sort_policy: value_desc
        space_audit:
          content_cell_count: 110
          placed_cell_count: 110
          empty_cell_pct: 0
          unplaced_regions: []
          largest_region:
            name: detail
            pct_of_content: 36
          balance_rationale: "Prioritizes readable hierarchy: 2-row KPI strip (18%), paired 5-row brand and scatter visuals (23% each), and 4-row full-width SKU table (36%) for uncrowded tabular inspection."

    - name: "Inventory & Distribution"
      role: detail
      archetype: Operational
      layout_variant: C
      variant_rationale: "Operations monitoring separates average stock snapshot trends per observation, delivery lead-time comparisons, zero-stock observation counts, and monthly/regional operational rows into a 2x2 diagnostic grid."
      navigation:
        - element: page_navigator
          action: PageNavigation
          target: "Executive Overview | Product & Brand Intelligence | Inventory & Distribution | Promotion & Commercial Analytics"
          label: "Report Navigation"
      page_background: "#F5F6F8"
      layout_summary: "Insight header, left rail with navigator and 4 operational slicers, 4-card operational KPI strip, and a 2x2 operational matrix (average stock snapshot trend, delivery lead time, zero-stock observations, operational table)."
      layout_contract:
        canvas:
          width: 1920
          height: 1080
          margin: 32
          gutter: 24
          snap: 8
        grid:
          columns: 12
          rows: 12
          regions:
            header: [1, 1, 13, 2]
            rail: [1, 2, 3, 13]
            kpis: [3, 2, 13, 4]
            tl: [3, 4, 8, 8]
            tr: [8, 4, 13, 8]
            bl: [3, 8, 8, 13]
            br: [8, 8, 13, 13]
        placements:
          - id: page_title
            region: header
            kind: textbox
            text: "Delivery Averages 3.00 Days; 2.02% Zero-Stock Observation Rate (3,860 Records)"
            purpose: "Surface operational delivery baseline and stock_available = 0 observation count without calling it a confirmed stockout rate."
          - id: nav_menu
            region: rail
            kind: pageNavigator
            slot: 1
            of: 5
          - id: ops_year_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_date[year]"
            slicer_type: dropdown
            slot: 2
            of: 5
          - id: ops_region_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_region[region]"
            slicer_type: dropdown
            slot: 3
            of: 5
          - id: ops_channel_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_channel[channel]"
            slicer_type: dropdown
            slot: 4
            of: 5
          - id: ops_pack_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_pack_type[pack_type]"
            slicer_type: dropdown
            slot: 5
            of: 5
          - id: ops_kpi_avg_stock
            region: kpis
            kind: cardVisual
            purpose: "Average stock snapshot per observation (never sum stock across dates)."
            field_bindings: "_Measures[Avg Stock Available]"
            color_strategy: measure_match
            insight_basis: "Average stock snapshot per observation (AVERAGE(fact_sales[stock_available])); never summed across dates."
            slot: 1
            of: 4
          - id: ops_kpi_zero_stock_rate
            region: kpis
            kind: cardVisual
            purpose: "Percentage of fact records where stock_available = 0 (Zero-Stock Observation Rate)."
            field_bindings: "_Measures[Zero-Stock Observation Rate]"
            color_strategy: measure_match
            insight_basis: "Percentage of fact records where stock_available = 0 (3,860 / 190,754 = 2.02%); not a confirmed stockout rate."
            slot: 2
            of: 4
          - id: ops_kpi_delivered_qty
            region: kpis
            kind: cardVisual
            purpose: "Total quantity delivered across selected scope."
            field_bindings: "_Measures[Total Delivered Qty]"
            color_strategy: measure_match
            slot: 3
            of: 4
          - id: ops_kpi_delivery_days
            region: kpis
            kind: cardVisual
            purpose: "Average delivery lead time in days."
            field_bindings: "_Measures[Avg Delivery Days]"
            color_strategy: measure_match
            slot: 4
            of: 4
          - id: monthly_avg_stock_trend
            region: tl
            kind: lineChart
            purpose: "How does the average stock snapshot per observation evolve month over month (never summed)?"
            field_bindings: { Category: "analytics dim_date[Year-Month]", Y: "_Measures[Avg Stock Available]" }
            sort_policy: natural_order
            color_strategy: measure_match
          - id: delivery_days_region_channel
            region: tr
            kind: clusteredBarChart
            purpose: "Which region and channel combinations show longer average delivery times?"
            field_bindings: { Category: "analytics dim_region[region]", Series: "analytics dim_channel[channel]", Y: "_Measures[Avg Delivery Days]" }
            sort_policy: value_desc
            color_strategy: unique
          - id: zero_stock_by_category
            region: bl
            kind: barChart
            purpose: "Which product categories have the most observations with stock_available = 0?"
            field_bindings: { Category: "analytics dim_product[category]", Y: "_Measures[Zero-Stock Observations]" }
            sort_policy: value_desc
            color_strategy: gradient
          - id: ops_exception_table
            region: br
            kind: tableEx
            purpose: "Monthly and regional operational summary showing average stock snapshot per observation, zero-stock observations, delivered qty, units sold, and delivery days."
            field_bindings: ["analytics dim_date[year]", "analytics dim_date[month_name]", "analytics dim_region[region]", "_Measures[Avg Stock Available]", "_Measures[Zero-Stock Observations]", "_Measures[Total Delivered Qty]", "_Measures[Total Units Sold]", "_Measures[Avg Delivery Days]"]
            sort_policy: natural_order
        space_audit:
          content_cell_count: 110
          placed_cell_count: 110
          empty_cell_pct: 0
          unplaced_regions: []
          largest_region:
            name: br
            pct_of_content: 23
          balance_rationale: "2-row KPI strip (18%) sits above four balanced operational quadrants (18%/18%/23%/23%) sized for chart readability and tabular legibility."

    - name: "Promotion & Commercial Analytics"
      role: detail
      archetype: Comparative
      layout_variant: A
      variant_rationale: "Descriptive comparison of promoted vs. non-promoted observation records pairs side-by-side average unit velocity with monthly promo share trends, a channel/pack matrix, and a right-sized 2-row promo summary table."
      navigation:
        - element: page_navigator
          action: PageNavigation
          target: "Executive Overview | Product & Brand Intelligence | Inventory & Distribution | Promotion & Commercial Analytics"
          label: "Report Navigation"
      page_background: "#F5F6F8"
      layout_summary: "Descriptive non-causal insight header, left rail with navigator and 4 commercial slicers, 4-card promo KPI strip, 50/50 comparison bar and monthly share trend, and 50/50 channel×pack matrix and right-sized promo summary table."
      layout_contract:
        canvas:
          width: 1920
          height: 1080
          margin: 32
          gutter: 24
          snap: 8
        grid:
          columns: 12
          rows: 12
          regions:
            header: [1, 1, 13, 2]
            rail: [1, 2, 3, 13]
            kpis: [3, 2, 13, 4]
            promo_comparison: [3, 4, 8, 9]
            promo_trend: [8, 4, 13, 9]
            pack_channel_matrix: [3, 9, 8, 13]
            promo_detail: [8, 9, 13, 12]
        placements:
          - id: page_title
            region: header
            kind: textbox
            text: "Promoted Records Represent 14.9% of Sales Records and 25.6% of Revenue (Descriptive, Non-Causal)"
            purpose: "Frame all promotion metrics strictly as descriptive observations rather than causal conclusions."
          - id: nav_menu
            region: rail
            kind: pageNavigator
            slot: 1
            of: 5
          - id: promo_year_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_date[year]"
            slicer_type: dropdown
            slot: 2
            of: 5
          - id: promo_category_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_product[category]"
            slicer_type: dropdown
            slot: 3
            of: 5
          - id: promo_channel_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_channel[channel]"
            slicer_type: dropdown
            slot: 4
            of: 5
          - id: promo_pack_slicer
            region: rail
            kind: slicer
            field_bindings: "analytics dim_pack_type[pack_type]"
            slicer_type: dropdown
            slot: 5
            of: 5
          - id: promo_kpi_revenue
            region: kpis
            kind: cardVisual
            purpose: "Total revenue observed on promoted records (promotion_flag = 1; no currency symbol)."
            field_bindings: "_Measures[Promo Revenue]"
            color_strategy: measure_match
            slot: 1
            of: 4
          - id: promo_kpi_share
            region: kpis
            kind: cardVisual
            purpose: "Share of total revenue observed on promoted records."
            field_bindings: "_Measures[Promo Revenue Share %]"
            color_strategy: measure_match
            comparison_basis: "Descriptive share of total revenue in current filter context; non-causal."
            slot: 2
            of: 4
          - id: promo_kpi_avg_units
            region: kpis
            kind: cardVisual
            purpose: "Observed average units sold per promoted record (descriptive, non-causal)."
            field_bindings: "_Measures[Promo Avg Units per Record]"
            color_strategy: measure_match
            comparison_basis: "Descriptive observation only — not causal."
            slot: 3
            of: 4
          - id: nonpromo_kpi_avg_units
            region: kpis
            kind: cardVisual
            purpose: "Observed average units sold per non-promoted record (descriptive baseline)."
            field_bindings: "_Measures[Non-Promo Avg Units per Record]"
            color_strategy: measure_match
            comparison_basis: "Observed non-promoted baseline for descriptive comparison."
            slot: 4
            of: 4
          - id: promo_vs_nonpromo_category
            region: promo_comparison
            kind: clusteredColumnChart
            purpose: "Descriptive comparison of observed average units per record between promoted and non-promoted records across categories (non-causal)."
            field_bindings: { Category: "analytics dim_product[category]", Series: "analytics fact_sales[Promotion Status]", Y: "_Measures[Avg Units per Record]" }
            sort_policy: value_desc
            color_strategy: unique
          - id: monthly_promo_share_trend
            region: promo_trend
            kind: lineChart
            purpose: "How does promotional revenue share vary month by month (descriptive)?"
            field_bindings: { Category: "analytics dim_date[Year-Month]", Y: "_Measures[Promo Revenue Share %]" }
            sort_policy: natural_order
            color_strategy: measure_match
          - id: channel_pack_promo_matrix
            region: pack_channel_matrix
            kind: matrix
            purpose: "Descriptive summary of promotional revenue share and weighted average selling price by channel and pack type (no currency symbol)."
            field_bindings: { Rows: "analytics dim_channel[channel]", Columns: "analytics dim_pack_type[pack_type]", Values: ["_Measures[Promo Revenue Share %]", "_Measures[Weighted Avg Selling Price]"] }
            sort_policy: category_asc
            color_strategy: measure_match
          - id: promo_summary_table
            region: promo_detail
            kind: tableEx
            purpose: "Side-by-side descriptive summary of promoted vs. non-promoted observation records (non-causal; no currency symbol)."
            field_bindings: ["analytics fact_sales[Promotion Status]", "_Measures[Sales Records]", "_Measures[Total Units Sold]", "_Measures[Total Revenue]", "_Measures[Avg Units per Record]", "_Measures[Weighted Avg Selling Price]"]
            sort_policy: value_desc
        space_audit:
          content_cell_count: 110
          placed_cell_count: 105
          empty_cell_pct: 5
          unplaced_regions: []
          largest_region:
            name: promo_comparison
            pct_of_content: 23
          balance_rationale: "Prioritizes visual proportion over forcing 0% grid occupancy: the 2-row promotional summary table uses 3 compact rows (14%) instead of stretching across 4 rows, leaving clean breathing space below while the comparison chart and trend share 23% each."
  interaction_pattern:
    drill_targets: []
    cross_filter_rules: "Default Filter behavior from bars/columns/tables/matrix to sibling visuals on the same page; keep slicers page-scoped unless global year sync is requested."
  accessibility:
    alt_text_strategy: "headline+trend for line charts; comparison framing for bar/column/scatter/matrix visuals noting descriptive non-causal promo comparisons, average stock snapshot per observation (never summed), and zero-stock observation rate (not confirmed stockouts)."
    contrast_notes: "WCAG AA (>= 4.5:1) verified palette using dark navy (#0B5394), teal (#008080), burnt orange (#C2410C), ochre (#B45309), and forest green (#2E7D32) against #FFFFFF/#F5F6F8 surfaces; no red-on-red or red/green pairs."
  theme:
    base: "references/design/assets/base.json adapted"
    user_overrides: "Local-only FHD 1920x1080 canvas; no profit/margin visuals; currency-neutral numeric formatting (no currency symbol); readability and spacing prioritized over 0% grid occupancy."
```

## Open items before authoring
1. **PBIP / PBIR save blocker:** `power_bi/` has no `.pbip` yet (active Desktop instance is unsaved). Before authoring begins, save a backup `.pbix` and use **File → Save as → Power BI project (`*.pbip`)** in Power BI Desktop with **Store reports using enhanced metadata format (PBIR)** enabled.
2. **Desktop Bridge named-pipe blocker:** `powerbi-desktop status` returned `BRIDGE_UNAVAILABLE` (`connect EPERM \\.\pipe\pbi-desktop-bridge-6456`) inside the sandbox. Verify **Enable external tool access to Power BI Desktop through secure local APIs** is enabled in Power BI Desktop and note that Desktop Bridge reload/screenshot commands may need execution outside the sandbox or manual Desktop reload verification.
3. **Semantic model write path:** With `powerbi-modeling-mcp` locked in `--readonly`, confirm whether you will create the `_Measures` table, calculated columns (`Promotion Status`, `Year-Month`), key hiding, `summarizeBy` fixes, `Sort By Column` rules, and Date Table marking manually in Power BI Desktop, or authorize direct TMDL edits inside `.SemanticModel/` once saved as `.pbip`.
4. **Visual identity & slicer sync:** Confirm whether you accept the proposed `Executive Analytical` light palette (`#F5F6F8` / `#0B5394` / `#008080` / `#C2410C`) and whether global `year`/`region`/`channel` slicers should stay page-local or sync across pages.

## Implementation notes
- Model changes: Blocked on `--readonly` MCP until user completes model prep in Power BI Desktop or authorizes TMDL edits on `.SemanticModel/`.
- PBIR/report authoring: Deferred until user approves this spec and saves `.pbip` / PBIR on disk.
- Validation: Once authored, run `powerbi-report-author validate "power_bi/<Project>.Report"` on every batch, plus live DAX parity checks via read-only `powerbi-modeling-mcp` against the 5 existing `reporting vw_*` views.
- Desktop screenshot verification: Attempt `powerbi-report-author preview --host desktop --screenshot` after resolving Desktop Bridge access (otherwise verify manually inside Power BI Desktop).
- Publishing boundary: Local PBIP only. No Microsoft Fabric publishing or REST API calls.
- Risks: `reporting vw_*` tables remain untouched until parity is confirmed; `2022` partial-year (`2022-01-21` start) and verified `20 -> 30` SKU expansion must stay visible in YoY commentary; `stock_available` must never be summed across dates; `Zero-Stock Observation Rate` is not a confirmed stockout rate; `promotion_flag` visuals must stay explicitly labeled descriptive and non-causal.
