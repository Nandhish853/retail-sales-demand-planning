# Strict Hiring Manager Review — Project 2 (`retail-sales-demand-planning`)

**Reviewer Persona:** Analytics Manager hiring for a Junior Data Analyst / MIS / Reporting / Demand Planning Analyst in Bengaluru (0–1 yr).

| Evaluation Dimension | Score (1–10) | Honest Critique & What Keeps It From 10 |
|---|---:|---|
| **Business Relevance** | **9 / 10** | Mirrors real retail/FMCG planning (store-family performance, payday/holiday cadence, promo lift, volatility CV, shock isolation). |
| **Data Quality & Validation** | **9 / 10** | Catches the real Favorita holiday fan-out bug (`3.00M → 3.05M`), transferred holidays, Christmas gaps, oil NaNs, and earthquake shock with automated tests. |
| **SQL Skill Demonstration** | **8.5 / 10** | Clean PostgreSQL DDL, holiday deduplication CTEs, YoY/MoM window functions, and CV volatility queries. |
| **Excel Skill Demonstration** | **9 / 10** | Complete working `.xlsx` workbook with LibreOffice-verified dynamic formulas (`SUMIFS`/`AVERAGEIFS`/`COUNTIFS`), native charts, live QA tab, and copy-paste Power Query M scripts. *(Note: currently loaded with `TEST_FIXTURE_ONLY` rows until you refresh with Kaggle CSVs.)* |
| **Power BI Skill Demonstration** | **N/A (Optional)** | Excel + Power Query + SQL + Python are the primary tools here; Power BI is deeply covered in Project 1. |
| **Analytical Reasoning** | **9 / 10** | Explicitly prevents the classic beginner mistake of calling Favorita `sales` "revenue", isolates the Apr 2016 earthquake shock, and avoids `transactions` forecast leakage. |
| **Business Recommendations** | **7 / 10 (Currently)** | Framework is disciplined, **pending your local run on the real 3.0M-row Kaggle CSVs** to replace fixture outputs with real findings (rises to **8.5–9/10** after refresh). |
| **Reproducibility** | **9 / 10** | Single-command schema validation, pipeline, baseline forecasting, and automated `unittest` checks. |
| **Documentation** | **9 / 10** | Complete data dictionary, cleaning log, Power Query M code, refresh SOP, and limitations. |
| **Interview Defensibility** | **8.5 / 10** | 20-point defense guide + checklist; depends on you personally refreshing the Excel workbook with real data and walking through every `SUMIFS` and Power Query step live. |
