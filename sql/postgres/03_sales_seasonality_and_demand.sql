-- Script 03: Store/Family Performance, Payday & Earthquake Isolation, Demand Volatility (CV)
SET search_path TO retail_raw;

-- Q1: Store Type & Family Unit Performance with Share %
SELECT
    s.type AS store_type,
    t.family,
    ROUND(SUM(t.sales)::NUMERIC, 2) AS total_units,
    ROUND(AVG(t.sales)::NUMERIC, 2) AS avg_daily_units,
    ROUND(100.0 * SUM(t.sales) / SUM(SUM(t.sales)) OVER (), 2) AS unit_share_pct
FROM train_sales t
JOIN stores s ON t.store_nbr = s.store_nbr
GROUP BY s.type, t.family
ORDER BY total_units DESC
LIMIT 20;

-- Q2: Monthly Unit Trend & Earthquake Window Flag (2016-04-16 to 2016-05-07)
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS sales_month,
        ROUND(SUM(sales)::NUMERIC, 2) AS total_units,
        ROUND(SUM(CASE WHEN date BETWEEN '2016-04-16' AND '2016-05-07' THEN sales ELSE 0 END)::NUMERIC, 2) AS earthquake_window_units
    FROM train_sales
    GROUP BY 1
)
SELECT
    sales_month,
    total_units,
    earthquake_window_units,
    ROUND(100.0 * (total_units - LAG(total_units) OVER (ORDER BY sales_month))
          / NULLIF(LAG(total_units) OVER (ORDER BY sales_month), 0), 2) AS mom_growth_pct
FROM monthly
ORDER BY sales_month;

-- Q3: Biweekly Payday Lift (15th & Last Day of Month) & Within-Family Promotion Lift
SELECT
    family,
    ROUND(AVG(CASE WHEN onpromotion > 0 THEN sales END)::NUMERIC, 2) AS avg_units_promoted,
    ROUND(AVG(CASE WHEN onpromotion = 0 THEN sales END)::NUMERIC, 2) AS avg_units_non_promoted,
    ROUND((AVG(CASE WHEN onpromotion > 0 THEN sales END)
          / NULLIF(AVG(CASE WHEN onpromotion = 0 THEN sales END), 0))::NUMERIC, 2) AS promo_lift_ratio,
    ROUND((STDDEV_SAMP(sales) / NULLIF(AVG(sales), 0))::NUMERIC, 2) AS demand_cv
FROM train_sales
WHERE sales > 0
GROUP BY family
ORDER BY total_units DESC;
