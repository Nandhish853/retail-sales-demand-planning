# Interview Defense Guide — Project 2 (Corporación Favorita Retail Demand Planning)

> **Golden Rule:** Never memorize paragraphs. Master the *business reasoning*, *data grain*, and *exact Excel/Power Query/SQL mechanics* so you can explain every tab and query in your own words.

### 1. 60-Second Explanation (Logic Blueprint)
(1) **Context:** Analyzed store × product-family × daily unit demand across 54 stores and 33 product families using Excel, Power Query, SQL, and Python. (2) **Key Data Challenges:** Prevented holiday-table join inflation (`3.00M → 3.05M` rows), handled transferred holidays and 4 missing Christmas closures, and isolated the April 16, 2016 earthquake shock. (3) **Outcome:** Built an automated, QA-reconciled Excel planning workbook and seasonal-naive baseline forecast framework.

### 2. 3-Minute Project Walkthrough
1. Retail planning objective & why Favorita beats Superstore/Rossmann (30s).
2. Unit volume vs. revenue clarification + 4 real-world data traps (45s).
3. Power Query M deduplication & dynamic Excel workbook architecture (45s).
4. Seasonality (December, weekends, biweekly paydays) & earthquake isolation (40s).
5. Baseline RMSLE validation & honest limitations (20s).

### 3–11. Core Defense Pillars
- **Business Problem:** Improve replenishment accuracy across 54 stores × 33 families without confusing exogenous shocks or holiday shifts for recurring seasonality.
- **Dataset:** Kaggle's 2021 Corporación Favorita competition (`train.csv` 3,000,888 rows, `stores.csv`, `oil.csv`, `holidays_events.csv`, `transactions.csv`; Academic/Non-Commercial license).
- **Cleaning Decisions:** Deduplicate `holidays_events.csv` after filtering `transferred = FALSE` and `type <> 'Work Day'`; forward-fill `oil.csv`; keep `sales = 0` rows flagged as unstocked vs. closed days; flag `2016-04-16`..`2016-05-07` earthquake shock.
- **Data Model:** `train_sales` (grain: `date, store_nbr, family`) linked 1:* from `stores`, `dim_date`, deduplicated `dim_holidays`, and filled `dim_oil`.
- **Metrics:** Total Unit Sales, Active Daily Units, Within-Family Promo Lift Ratio, Payday Lift %, Demand CV (`STDDEV / AVG`), and 7-day Seasonal Naive RMSLE.
- **SQL & Excel Architecture:** PostgreSQL DDL + QA fan-out proof + Power Query M scripts + Excel `Management_Summary`, `Monthly_Trend_Seasonality`, `Data_Quality_Checks`, and `Refresh_and_PowerQuery_SOP`.
- **Limitations:** No price/margin (units only), no stockout indicator, no discount depth %, historical 2013–2017 window.

### 12. Difficult Interviewer Questions
- *"Why didn't you calculate profit margin or revenue?"* → Because `train.csv` only contains unit volume/weight (`sales`) with no unit-price or COGS table; fabricating prices would invalidate the analysis.
- *"Why didn't you include `transactions.csv` in your demand forecast?"* → `transactions` is missing for the entire `test.csv` future horizon, so using contemporaneous transactions causes target leakage.
- *"How did you catch the holiday join bug?"* → Compared row count and `SUM(sales)` before and after joining `holidays_events.csv`; saw row count jump from `3,000,888` to `3,054,348`.

### 13–14. Follow-Up & Business Case Questions
- *"A store manager says April demand always spikes 40%—should we raise next April's inventory by 40%?"* → No; check if the spike came from the April 16, 2016 earthquake relief surge and compare April 2014/2015/2017 baselines instead.
- *"How do you distinguish an underperforming store from a store that simply doesn't carry `BOOKS`?"* → Flag `SUM(sales) = 0` store-families as unstocked assortment before benchmarking store averages.

### 15–17. Live Practical Exercises (SQL, Excel, Power BI/DAX)
- **SQL:** Write a query deduplicating `holidays_events` to 1 row per date and verifying `COUNT(*)` before vs. after `LEFT JOIN`.
- **Excel:** Recreate the `Management_Summary` `SUMIF`/`COUNTIFS` table and `Data_Quality_Checks` reconciliation formula from scratch on `Fact_Sales_Data`.
- **Power Query:** Explain `Table.Group` + `Table.FillDown` in `favorita_power_query_m_scripts.pq`.

### 18–20. Shallow-Understanding Trap Questions, Answer Pattern & Study Topics
- **Trap:** *"What does `transferred = TRUE` mean in `holidays_events.csv`?"* → It means the holiday was **moved away** from that date, so that date behaved like a normal workday!
- **Study Topics:** Excel `SUMIFS`/`AVERAGEIFS`/`COUNTIFS`/`IFERROR`, Power Query `Table.Group`/`FillDown`, SQL `LAG()`/`STDDEV_SAMP()`, and RMSLE vs. RMSE for skewed retail demand.
