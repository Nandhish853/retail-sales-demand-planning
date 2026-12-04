# Canonical Retail & Demand Planning KPI Definitions

| KPI | Exact Definition | Unit / Caution |
|---|---|---|
| **Total Unit Sales** | `SUM(sales)` | **Units / kg** (NOT monetary revenue) |
| **Active Store-Family Avg Daily Units** | `SUM(sales) / COUNT(active store-family-days)` | Excludes completely unstocked store-families |
| **Promo Lift Ratio** | `Avg Daily Units (onpromotion > 0) / Avg Daily Units (onpromotion = 0)` | Computed within the same `family` to avoid mix bias |
| **Payday Lift %** | `(Avg Daily Units on 15th & Month-End - Non-Payday Avg) / Non-Payday Avg` | Captures Ecuador biweekly wage spikes |
| **Coefficient of Variation (CV)** | `STDDEV(daily_sales) / NULLIF(AVG(daily_sales), 0)` | Measures demand volatility per store-family for safety-stock planning |
| **Baseline Forecast Error (RMSLE)** | `SQRT(AVG((LN(pred + 1) - LN(actual + 1))^2))` | Official Favorita evaluation metric; penalizes under- and over-forecasting proportionally |
