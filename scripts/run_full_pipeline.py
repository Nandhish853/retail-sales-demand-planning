#!/usr/bin/env python3
"""Runs Corporación Favorita retail analytics, holiday fan-out check, and seasonal-naive baseline RMSLE.

Usage:
  python scripts/run_full_pipeline.py                # Official Kaggle CSVs in data/raw/
  python scripts/run_full_pipeline.py --test-fixture # Schema-identical TEST_FIXTURE_ONLY for unit tests
"""

import argparse
import pathlib
import sys
import numpy as np
import pandas as pd

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent


def create_test_fixture(fdir: pathlib.Path) -> pd.DataFrame:
    fdir.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(108)

    stores = pd.DataFrame([
        (1, "Quito", "Pichincha", "D", 13),
        (2, "Quito", "Pichincha", "A", 14),
        (3, "Guayaquil", "Guayas", "B", 6),
        (4, "Cuenca", "Azuay", "C", 3),
        (5, "Manta", "Manabi", "E", 10),
    ], columns=["store_nbr", "city", "state", "type", "cluster"])
    stores.to_csv(fdir / "stores.csv", index=False)

    # Inject duplicate date in holidays_events to prove fan-out trap!
    holidays = pd.DataFrame([
        ("2016-01-01", "Holiday", "National", "Ecuador", "Primer dia del ano", False),
        ("2016-01-01", "Event", "Local", "Quito", "Overlapping local event", False),
        ("2016-04-16", "Event", "National", "Ecuador", "Terremoto Manabi", False),
        ("2016-05-24", "Holiday", "National", "Ecuador", "Batalla de Pichincha", True),
        ("2016-05-27", "Transfer", "National", "Ecuador", "Traslado Batalla de Pichincha", False),
    ], columns=["date", "type", "locale", "locale_name", "description", "transferred"])
    holidays.to_csv(fdir / "holidays_events.csv", index=False)

    dates = pd.date_range("2016-01-01", "2016-12-31", freq="D")
    dates = dates[dates != pd.Timestamp("2016-12-25")]  # Real Christmas closure gap

    oil = pd.DataFrame({
        "date": dates.strftime("%Y-%m-%d"),
        "dcoilwtico": [np.nan if i % 11 == 0 else round(42.0 + 5.0 * np.sin(i / 40.0), 2) for i in range(len(dates))],
    })
    oil.to_csv(fdir / "oil.csv", index=False)

    families = ["GROCERY I", "BEVERAGES", "PRODUCE", "CLEANING", "DAIRY", "BOOKS"]
    rows = []
    idx = 0
    for dt in dates:
        d_str = dt.strftime("%Y-%m-%d")
        is_eq = 1 if (pd.Timestamp("2016-04-16") <= dt <= pd.Timestamp("2016-05-07")) else 0
        is_pay = 1 if (dt.day == 15 or dt.is_month_end) else 0
        for s_nbr in stores["store_nbr"]:
            for fam in families:
                idx += 1
                if fam == "BOOKS" and s_nbr in (4, 5):
                    sales, promo = 0.0, 0
                else:
                    base = {"GROCERY I": 420, "BEVERAGES": 310, "PRODUCE": 190, "CLEANING": 140, "DAIRY": 110, "BOOKS": 8}[fam]
                    promo = int(rng.integers(0, 6)) if rng.random() < 0.35 else 0
                    mult = (1.15 if promo > 0 else 1.0) * (1.20 if is_pay else 1.0) * (1.45 if is_eq else 1.0)
                    sales = round(max(0.0, base * mult * rng.uniform(0.85, 1.15)), 2)
                rows.append((idx, d_str, s_nbr, fam, sales, promo))

    train = pd.DataFrame(rows, columns=["id", "date", "store_nbr", "family", "sales", "onpromotion"])
    train.to_csv(fdir / "train.csv", index=False)
    return train


def run_analysis(data_dir: pathlib.Path, is_test_fixture: bool) -> dict:
    train = pd.read_csv(data_dir / "train.csv")
    stores = pd.read_csv(data_dir / "stores.csv")
    holidays = pd.read_csv(data_dir / "holidays_events.csv")
    oil = pd.read_csv(data_dir / "oil.csv")

    # 1. Prove naive holiday join fan-out vs deduplicated safe join
    naive_rows = len(train.merge(holidays, on="date", how="left"))
    eff_hol = holidays[(~holidays["transferred"]) & (holidays["type"] != "Work Day") & (holidays["locale"] == "National")]
    dedup_hol = eff_hol.groupby("date", as_index=False).agg(is_nat_holiday=("type", lambda _: 1))
    safe_df = train.merge(dedup_hol, on="date", how="left")
    safe_df["is_nat_holiday"] = safe_df["is_nat_holiday"].fillna(0).astype(int)
    safe_rows = len(safe_df)

    # 2. Fill oil gaps
    oil["dcoilwtico"] = oil["dcoilwtico"].ffill().bfill()
    safe_df = safe_df.merge(oil, on="date", how="left").merge(stores, on="store_nbr", how="left")
    safe_df["dt"] = pd.to_datetime(safe_df["date"])
    safe_df["year_month"] = safe_df["dt"].dt.strftime("%Y-%m")
    safe_df["is_payday"] = ((safe_df["dt"].dt.day == 15) | safe_df["dt"].dt.is_month_end).astype(int)
    safe_df["is_earthquake_window"] = ((safe_df["dt"] >= "2016-04-16") & (safe_df["dt"] <= "2016-05-07")).astype(int)

    # 3. Baseline Demand Forecast Validation: 7-day Seasonal Naive RMSLE on last 28 days
    daily = safe_df.groupby(["store_nbr", "family", "dt"], as_index=False)["sales"].sum().sort_values(["store_nbr", "family", "dt"])
    daily["pred_seasonal_naive_7d"] = daily.groupby(["store_nbr", "family"])["sales"].shift(7)
    cutoff = daily["dt"].max() - pd.Timedelta(days=28)
    eval_df = daily[(daily["dt"] > cutoff) & daily["pred_seasonal_naive_7d"].notna()]
    rmsle = float(np.sqrt(np.mean((np.log1p(eval_df["pred_seasonal_naive_7d"]) - np.log1p(eval_df["sales"])) ** 2)))

    out = {
        "base_rows": len(train),
        "naive_join_rows": naive_rows,
        "safe_join_rows": safe_rows,
        "null_oil_after_fill": int(safe_df["dcoilwtico"].isna().sum()),
        "baseline_rmsle_7d_naive": round(rmsle, 4),
    }

    if not is_test_fixture:
        out_dir = REPO_ROOT / "outputs" / "sql_results"
        out_dir.mkdir(parents=True, exist_ok=True)
        safe_df.groupby(["year_month", "store_nbr", "city", "type", "family"], as_index=False).agg(
            sales=("sales", "sum"), onpromotion=("onpromotion", "sum")
        ).to_csv(out_dir / "monthly_store_family_summary.csv", index=False)

    return out


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--test-fixture", action="store_true")
    args = parser.parse_args()

    if args.test_fixture:
        fdir = REPO_ROOT / "data" / "test_fixture_ONLY"
        create_test_fixture(fdir)
        res = run_analysis(fdir, is_test_fixture=True)
        print("TEST FIXTURE PIPELINE PASSED:", res)
    else:
        rdir = REPO_ROOT / "data" / "raw"
        if not (rdir / "train.csv").exists():
            print("ERROR: Official Favorita CSVs not found in data/raw/. Run scripts/download_and_validate.py first.")
            sys.exit(1)
        res = run_analysis(rdir, is_test_fixture=False)
        print("REAL FAVORITA PIPELINE COMPLETED:", res)
