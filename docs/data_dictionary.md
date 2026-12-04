# Data Dictionary — Corporación Favorita Store Sales (Kaggle 2021)

Source: [Store Sales — Time Series Forecasting](https://www.kaggle.com/competitions/store-sales-time-series-forecasting) (Academic, Non-Commercial Use Only).

| File | Official Rows | Columns | Grain & Notes |
|---|---:|---|---|
| `train.csv` | 3,000,888 | `id`, `date`, `store_nbr`, `family`, `sales`, `onpromotion` | 54 stores × 33 families × 1,684 dates (`2013-01-01`–`2017-08-15`; missing 4 Christmas days). `sales` = unit sales (float, allows fractional weights like kg); zero negative values. |
| `stores.csv` | 54 | `store_nbr`, `city`, `state`, `type`, `cluster` | 5 store types (`A`–`E`), 17 clusters, 22 cities. |
| `oil.csv` | 1,218 | `date`, `dcoilwtico` | Daily WTI crude oil price (`2013-01-01`–`2017-08-31`); missing weekends/holidays + 43 `NaN`s. |
| `holidays_events.csv` | 350 | `date`, `type`, `locale`, `locale_name`, `description`, `transferred` | `type`: `Holiday`, `Transfer`, `Additional`, `Bridge`, `Work Day`, `Event`. Multiple rows share dates — MUST deduplicate before joining. |
| `transactions.csv` | 83,488 | `date`, `store_nbr`, `transactions` | Daily receipt count per store (train period only; 118 store-dates missing; absent in test). |
