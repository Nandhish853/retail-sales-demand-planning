-- Script 02: Retail Data Quality Audit & Holiday Fan-Out Proof
SET search_path TO retail_raw;

-- QA-1: Holiday Join Inflation Proof (Naive Join vs. Deduplicated National Holiday Join)
WITH raw_cnt AS (SELECT COUNT(*) AS base_rows, SUM(sales) AS base_units FROM train_sales),
naive_join AS (
    SELECT COUNT(*) AS naive_rows, SUM(t.sales) AS naive_units
    FROM train_sales t LEFT JOIN holidays_events h ON t.date = h.date
),
dedup_holidays AS (
    SELECT date, MAX(1) AS is_nat_holiday
    FROM holidays_events
    WHERE transferred = FALSE AND type <> 'Work Day' AND locale = 'National'
    GROUP BY date
),
safe_join AS (
    SELECT COUNT(*) AS safe_rows, SUM(t.sales) AS safe_units
    FROM train_sales t LEFT JOIN dedup_holidays h ON t.date = h.date
)
SELECT r.base_rows, n.naive_rows, s.safe_rows,
       ROUND((n.naive_units - r.base_units)::NUMERIC, 2) AS naive_unit_inflation,
       ROUND((s.safe_units  - r.base_units)::NUMERIC, 2) AS safe_unit_diff
FROM raw_cnt r CROSS JOIN naive_join n CROSS JOIN safe_join s;

-- QA-2: Zero-Sales Audit & Missing Oil Prices
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN sales = 0 THEN 1 ELSE 0 END) AS zero_sales_rows,
    ROUND(100.0 * SUM(CASE WHEN sales = 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS zero_sales_pct
FROM train_sales;

SELECT COUNT(*) AS total_oil_rows,
       SUM(CASE WHEN dcoilwtico IS NULL THEN 1 ELSE 0 END) AS null_oil_prices
FROM oil;
