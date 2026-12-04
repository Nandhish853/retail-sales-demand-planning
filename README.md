# Retail Sales Performance & Demand Planning (Corporación Favorita)

An end-to-end **Excel + Power Query + SQL (PostgreSQL/SQLite) + Python** retail analytics and demand-planning portfolio project built for the **Corporación Favorita Store Sales** dataset (54 stores × 33 product families × 1,684 daily dates = 3,000,888 rows).

> **Integrity & Reproducibility Notice:** Kaggle's competition rules permit **Academic / Non-Commercial Portfolio Use Only** and raw CSVs are not redistributed here. All SQL scripts, Power Query M transformations, Excel workbook formulas (`excel/Retail_Sales_Demand_Planning_Workbook.xlsx`), and Python seasonality/baseline forecasting pipelines are built for the exact official Favorita schema and unit-tested offline using a clearly labeled `TEST_FIXTURE_ONLY` dataset. **No test-fixture values are reported as real Corporación Favorita business findings.** Place the official Kaggle CSVs into `data/raw/` and run `python scripts/run_full_pipeline.py` to populate genuine Favorita outputs.

## 1. Business Problem & Scope
Retail operations and merchandising leaders need to answer seven practical planning questions:
1. Which stores, store types (`A`–`E`), cities, and product families drive total **unit sales volume**? *(Note: `sales` is unit volume / fractional weight, NOT monetary revenue — there is no price column in this dataset.)*
2. What are the monthly, day-of-week, and biweekly payday (15th & month-end) seasonality patterns?
3. Which stores or product families underperform peers or exhibit chronic zero-sales days?
4. How do promotions (`onpromotion`) and effective holidays affect unit demand?
5. How should exogenous shocks—specifically the **April 16, 2016 Ecuador earthquake**—be isolated from baseline seasonality?
6. Does the data support a credible baseline demand forecast (e.g., seasonal naive vs. calendar-regression baseline evaluated via RMSLE/WAPE)?
7. What concrete inventory, replenishment, and promotional planning actions should management take?

## 2. Dataset Source & License
- **Canonical Source:** [Store Sales — Time Series Forecasting (Kaggle)](https://www.kaggle.com/competitions/store-sales-time-series-forecasting)
- **License:** Competition Use and Academic, Non-Commercial Use Only ([Kaggle Competition Rules](https://www.kaggle.com/competitions/store-sales-time-series-forecasting/rules)).
- **Core Tables:** `train.csv` (3,000,888 rows), `stores.csv` (54 rows), `oil.csv` (1,218 rows), `holidays_events.csv` (350 rows), `transactions.csv` (83,488 rows).

## 3. Real-World Retail Data Traps Handled
- **Unit Volume vs. Revenue:** All KPIs explicitly measure **Unit Volume / Demand** (not dollars/margin).
- **Holiday Join Inflation Trap:** Joining `holidays_events.csv` directly on `date` inflates `train.csv` from `3,000,888` to `3,054,348` rows due to overlapping local/national events. Fixed by filtering `transferred == False` and deduplicating/aggregating by `(date, locale, locale_name)` in both SQL and Power Query M.
- **Transferred Holidays & Bridge/Work Days:** Rows with `transferred == True` were NOT celebrated on that date; the celebrated day is the corresponding `type == 'Transfer'` row.
- **4 Missing Christmas Days:** `2013-12-25`..`2016-12-25` are absent (stores closed); calendar scaffolding prevents broken lag/rolling windows.
- **April 16, 2016 Earthquake Shock:** Flagged explicitly (`is_earthquake_window`) so relief-buying spikes do not corrupt April seasonality.
- **Oil Price Gaps (`43 NaNs` + weekends):** Reindexed to a full daily calendar and forward-filled/interpolated.
- **31.3% Zero-Sales Rows:** Distinguished between unstocked store-families (zero across entire window) vs. active store-families with intermittent/closed-day zeros.

## 4. Repository Structure
```
retail-sales-demand-planning/
├── README.md
├── requirements.txt
├── .gitignore
├── data/
│   ├── raw/                                     # Place 5 official Kaggle Favorita CSVs here
│   └── test_fixture_ONLY/                       # Auto-generated for unit testing only
├── docs/
│   ├── business_problem.md
│   ├── data_dictionary.md
│   ├── data_cleaning_decisions.md
│   ├── kpi_definitions.md
│   ├── findings_and_recommendations.md
│   ├── limitations_and_next_steps.md
│   └── strict_hiring_manager_review.md
├── excel/
│   ├── Retail_Sales_Demand_Planning_Workbook.xlsx  # Working, validated Excel workbook
│   └── power_query/
│       └── favorita_power_query_m_scripts.pq       # Complete Power Query M scripts
├── sql/
│   └── postgres/
│       ├── 01_create_tables.sql
│       ├── 02_data_quality_and_reconciliation.sql
│       └── 03_sales_seasonality_and_demand.sql
├── scripts/
│   ├── download_and_validate.py
│   └── run_full_pipeline.py
├── powerbi/
│   └── screenshots/
├── interview_prep/
│   ├── INTERVIEW_DEFENSE_GUIDE.md
│   └── PROJECT_DEFENSE_CHECKLIST.md
└── tests/
    └── test_retail_pipeline.py
```

## 5. Reproduction Instructions
1. `pip install -r requirements.txt`
2. Download the 5 official CSVs from [Kaggle](https://www.kaggle.com/competitions/store-sales-time-series-forecasting) into `data/raw/` and run `python scripts/download_and_validate.py`.
3. Run `python scripts/run_full_pipeline.py` to generate verified SQL outputs, baseline forecast accuracy (Seasonal Naive vs. Calendar Ridge/Baseline on RMSLE), charts, and refresh the Excel workbook.
4. Run offline unit & reconciliation tests anytime: `python -m unittest discover -s tests -v`.
