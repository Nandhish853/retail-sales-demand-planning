// ============================================================================
// Corporación Favorita — Power Query M Scripts (Excel / Power BI)
// Update pDataFolder parameter to your local data/raw/ folder path.
// ============================================================================

// 1. Parameter: pDataFolder
"C:\Projects\retail-sales-demand-planning\data\raw\" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]

// 2. Query: dim_stores
let
    Source = Csv.Document(File.Contents(pDataFolder & "stores.csv"), [Delimiter=",", Columns=5, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(PromotedHeaders, {
        {"store_nbr", Int64.Type}, {"city", type text}, {"state", type text},
        {"type", type text}, {"cluster", Int64.Type}
    })
in
    Typed

// 3. Query: dim_holidays_dedup (Prevents 3,000,888 -> 3,054,348 join fan-out!)
let
    Source = Csv.Document(File.Contents(pDataFolder & "holidays_events.csv"), [Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(PromotedHeaders, {
        {"date", type date}, {"type", type text}, {"locale", type text},
        {"locale_name", type text}, {"description", type text}, {"transferred", type logical}
    }),
    // Exclude non-celebrated original dates (transferred = true) and Work Days
    EffectiveOnly = Table.SelectRows(Typed, each ([transferred] = false) and ([type] <> "Work Day")),
    NationalOnly = Table.SelectRows(EffectiveOnly, each [locale] = "National"),
    // Deduplicate to 1 row per date so Left Join never inflates fact rows
    Deduplicated = Table.Group(NationalOnly, {"date"}, {
        {"is_national_holiday", each 1, Int64.Type},
        {"holiday_description", each Text.Combine(List.Distinct([description]), "; "), type text}
    })
in
    Deduplicated

// 4. Query: dim_oil_filled (Forward-fills weekends and 43 NaN values)
let
    Source = Csv.Document(File.Contents(pDataFolder & "oil.csv"), [Delimiter=",", Columns=2, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(PromotedHeaders, {{"date", type date}, {"dcoilwtico", type number}}),
    Sorted = Table.Sort(Typed, {{"date", Order.Ascending}}),
    FilledDown = Table.FillDown(Sorted, {"dcoilwtico"}),
    FilledUp = Table.FillUp(FilledDown, {"dcoilwtico"})
in
    FilledUp

// 5. Query: fact_train_monthly_agg (Aggregates 3M daily rows cleanly for Excel workbook)
let
    Source = Csv.Document(File.Contents(pDataFolder & "train.csv"), [Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(PromotedHeaders, {
        {"id", Int64.Type}, {"date", type date}, {"store_nbr", Int64.Type},
        {"family", type text}, {"sales", type number}, {"onpromotion", Int64.Type}
    }),
    AddYearMonth = Table.AddColumn(Typed, "year_month", each Date.ToText([date], "yyyy-MM"), type text),
    AddEarthquakeFlag = Table.AddColumn(AddYearMonth, "is_earthquake_window", each if [date] >= #date(2016,4,16) and [date] <= #date(2016,5,7) then 1 else 0, Int64.Type),
    Grouped = Table.Group(AddEarthquakeFlag, {"year_month", "store_nbr", "family"}, {
        {"total_unit_sales", each List.Sum([sales]), type number},
        {"promoted_item_days", each List.Sum([onpromotion]), Int64.Type},
        {"zero_sales_days", each List.Count(List.Select([sales], each _ = 0)), Int64.Type},
        {"active_days", each Table.RowCount(_), Int64.Type}
    })
in
    Grouped
