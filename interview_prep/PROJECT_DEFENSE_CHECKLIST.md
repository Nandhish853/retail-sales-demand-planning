# Project 2 Defense Checklist — Verify Before Listing on Resume/LinkedIn

- [ ] Downloaded all 5 official Favorita CSVs from Kaggle into `data/raw/` and passed `python scripts/download_and_validate.py`.
- [ ] Ran `python scripts/run_full_pipeline.py` and `python -m unittest discover -s tests -v`.
- [ ] Refreshed `excel/Retail_Sales_Demand_Planning_Workbook.xlsx` with real Favorita aggregates and verified all 4 `PASS` checks on `Data_Quality_Checks`.
- [ ] Can explain why `sales` is Unit Volume (not revenue) and why `transactions` cannot be used contemporaneously in forecasting.
- [ ] Can explain `transferred = TRUE` holidays, the `3.00M → 3.05M` holiday join inflation trap, and the April 16, 2016 earthquake shock without notes.
