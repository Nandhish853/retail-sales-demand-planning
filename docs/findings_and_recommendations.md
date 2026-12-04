# Management Findings & Recommendations

> **Strict Truthfulness Status:** Because raw Kaggle competition files are not redistributed in this repository, **no real Corporación Favorita numerical findings are hardcoded here.**
> Place the 5 official CSVs into `data/raw/` and run `python scripts/run_full_pipeline.py` to generate `outputs/real_favorita_findings.md` with 100% genuine figures from the 3.0M-row dataset.

## Planning Recommendations Structure (Populated After Real-Data Run)
1. **Assortment & Underperforming Store-Families:** Separate unstocked categories from genuinely underperforming active store-families (below 25th percentile of same-type peers).
2. **Cadence-Driven Replenishment:** Align replenishment safety stock to weekend peaks, biweekly paydays (15th & month-end), and December surge—while excluding the April 2016 earthquake shock from April baseline targets.
3. **Promotion Efficiency:** Compare within-family promo lift against baseline volatility (CV) to identify families where promotions genuinely expand volume vs. pull forward demand.
4. **Additional Data Management Should Collect:** Unit selling prices & gross margins (to move from unit volume to profit planning), stockout/inventory-on-hand logs (to separate zero-demand from out-of-stock zeros), and promotional discount depth %.
