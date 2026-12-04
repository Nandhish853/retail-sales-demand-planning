# Data Cleaning & Transformation Decisions Log

| # | Data Issue | Exact Rule Applied | Planning Impact |
|---|---|---|---|
| 1 | **Holiday Join Fan-Out** (`3,000,888` → `3,054,348` rows) | Filter `transferred = FALSE`, exclude `Work Day` from holiday flags, and collapse to 1 row per `(date, locale, locale_name)` before left-joining. | Guarantees 100% row-count preservation and zero inflated unit sales. |
| 2 | **4 Missing Christmas Days** | Build a complete daily calendar table (`2013-01-01`–`2017-08-15`) flagging `is_christmas_closure = TRUE`. | Prevents 7-day/28-day rolling averages from shifting across Dec 25. |
| 3 | **31.3% Zero-Sales Rows** | Flag store-families with `SUM(sales) = 0` as `unstocked_assortment` rather than deleting zeros. | Keeps store-type benchmarks accurate instead of penalizing stores for uncarried categories. |
| 4 | **April 16, 2016 Earthquake Shock** | Flag `2016-04-16` through `2016-05-07` as `is_earthquake_window = TRUE` in both Excel and SQL. | Allows planners to compare raw vs. shock-adjusted April baselines. |
| 5 | **Oil Price Gaps (43 NaNs + Weekends)** | Reindex `oil.csv` to daily calendar and forward-fill (`ffill`) + backfill (`bfill`) `2013-01-01`. | Eliminates join nulls in macroeconomic correlation checks. |
| 6 | **`transactions.csv` Leakage Risk** | Use `transactions` only for historical basket-size diagnostics (`units / transactions`), never as a contemporaneous forecast input. | Prevents data leakage since future footfall is unavailable in `test.csv`. |
