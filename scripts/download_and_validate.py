#!/usr/bin/env python3
"""Validates all 5 core Corporación Favorita Kaggle CSVs in data/raw/."""

import pathlib
import sys
import pandas as pd

EXPECTED = {
    "train.csv": ["id", "date", "store_nbr", "family", "sales", "onpromotion"],
    "stores.csv": ["store_nbr", "city", "state", "type", "cluster"],
    "oil.csv": ["date", "dcoilwtico"],
    "holidays_events.csv": ["date", "type", "locale", "locale_name", "description", "transferred"],
    "transactions.csv": ["date", "store_nbr", "transactions"],
}


def validate(raw_dir: pathlib.Path) -> bool:
    ok = True
    for fname, cols in EXPECTED.items():
        p = raw_dir / fname
        if not p.exists():
            print(f"  [MISSING] {fname}")
            ok = False
            continue
        actual = list(pd.read_csv(p, nrows=5).columns)
        if actual != cols:
            print(f"  [SCHEMA MISMATCH] {fname}: expected {cols}, got {actual}")
            ok = False
        else:
            print(f"  [OK] {fname}")
    return ok


if __name__ == "__main__":
    rdir = pathlib.Path(__file__).resolve().parent.parent / "data" / "raw"
    if not validate(rdir):
        print("\nDownload from: https://www.kaggle.com/competitions/store-sales-time-series-forecasting")
        sys.exit(1)
    print("\nAll 5 official Favorita CSVs validated!")
