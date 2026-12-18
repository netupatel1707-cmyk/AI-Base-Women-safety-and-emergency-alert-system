// ============================================================================
// AI Women Safety & Emergency Alert System -> Power BI Desktop : Power Query (M)
// Power BI Desktop: Home > Transform data > New Source > Blank Query,
// then Home > Advanced Editor and paste ONE block below per query.
// Rename each query to the name in its header (right-click > Rename).
// Order: UseCsvFolder, ServerUrl, ApiKey, CsvFolder, fnGetTable, then the tables.
// ============================================================================


// ---------- Query name: UseCsvFolder -----------------------------------------
// false = read live from the running Flask app (recommended)
// true  = read CSV files from a folder (Power BI page > "Download all as ZIP",
//         or the ready copy in powerbi\sample-data)
false meta [IsParameterQuery = true, Type = "Logical", IsParameterQueryRequired = true]


// ---------- Query name: ServerUrl --------------------------------------------
// Address of the Flask app (no slash at the end)
"http://127.0.0.1:5000" meta [IsParameterQuery = true, Type = "Text", IsParameterQueryRequired = true]


// ---------- Query name: ApiKey -----------------------------------------------
// Same value as the WS_API_KEY environment variable on the server ("" if not set)
"" meta [IsParameterQuery = true, Type = "Text", IsParameterQueryRequired = false]


// ---------- Query name: CsvFolder --------------------------------------------
// Folder with the CSV files (no slash at the end)
"C:\WomenSafetyAI\Women-Safety-Alert-System\powerbi\sample-data" meta [IsParameterQuery = true, Type = "Text", IsParameterQueryRequired = true]


// ---------- Query name: fnGetTable -------------------------------------------
// Returns one feed: Crimes, DistrictYear, RiskForecast, Backtest, ModelMetrics, FeatureImportance, Alerts
(name as text) as table =>
let
    Raw =
        if UseCsvFolder then
            File.Contents(CsvFolder & "\" & name & ".csv")
        else
            Web.Contents(
                ServerUrl,
                [RelativePath = "api/powerbi/" & name & ".csv",
                 Query = if ApiKey = "" then [] else [key = ApiKey],
                 Timeout = #duration(0, 0, 5, 0)]),
    Csv = Csv.Document(Raw, [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Csv, [PromoteAllScalars = true])
in
    Promoted


// ---------- Query name: Crimes -----------------------------------------------
// Long format: one row per district, year and crime head (2001-2013, about 65,700 rows)
let
    Source = fnGetTable("Crimes"),
    Typed = Table.TransformColumnTypes(Source, {
        {"state", type text}, {"district", type text}, {"year", Int64.Type},
        {"crime_head", type text}, {"cases", Int64.Type}, {"special_unit", Int64.Type}}, "en-US"),
    District = Table.TransformColumns(Typed, {{"district", Text.Proper, type text}}),
    UnitType = Table.AddColumn(District, "unit_type", each
        if [special_unit] = 1 then "Railway / special unit" else "Police district", type text)
in
    UnitType


// ---------- Query name: DistrictYear -----------------------------------------
// Wide format: one row per district and year, all 7 crime heads + total + risk level
let
    Source = fnGetTable("DistrictYear"),
    Typed = Table.TransformColumnTypes(Source, {
        {"state", type text}, {"district", type text}, {"year", Int64.Type},
        {"rape", Int64.Type}, {"kidnapping", Int64.Type}, {"dowry_deaths", Int64.Type},
        {"assault_modesty", Int64.Type}, {"insult_modesty", Int64.Type}, {"cruelty_husband", Int64.Type},
        {"importation", Int64.Type}, {"total", Int64.Type}, {"special_unit", Int64.Type}, {"level", type text}}, "en-US"),
    District = Table.TransformColumns(Typed, {{"district", Text.Proper, type text}}),
    LevelOrder = Table.AddColumn(District, "level_order", each
        if [level] = "Low" then 1 else if [level] = "Moderate" then 2 else if [level] = "High" then 3 else 4, Int64.Type)
in
    LevelOrder


// ---------- Query name: RiskForecast -----------------------------------------
// AI forecast for the next year (2014) for every district: cases, 80% range, risk level, safety score
let
    Source = fnGetTable("RiskForecast"),
    Typed = Table.TransformColumnTypes(Source, {
        {"state", type text}, {"district", type text}, {"forecast_year", Int64.Type}, {"special_unit", Int64.Type},
        {"cases_last_year", Int64.Type}, {"forecast", type number}, {"low", type number}, {"high", type number},
        {"level", type text}, {"safety_score", type number}, {"trend_pct", type number},
        {"forecast_rape", type number}, {"forecast_kidnapping", type number}, {"forecast_dowry_deaths", type number},
        {"forecast_assault_modesty", type number}, {"forecast_insult_modesty", type number},
        {"forecast_cruelty_husband", type number}, {"forecast_importation", type number}}, "en-US"),
    District = Table.TransformColumns(Typed, {{"district", Text.Proper, type text}}),
    LevelOrder = Table.AddColumn(District, "level_order", each
        if [level] = "Low" then 1 else if [level] = "Moderate" then 2 else if [level] = "High" then 3 else 4, Int64.Type),
    // Text for the map visual (Bing geocodes "district, state, India")
    MapLocation = Table.AddColumn(LevelOrder, "map_location", each [district] & ", " & [state] & ", India", type text)
in
    MapLocation


// ---------- Query name: Backtest ---------------------------------------------
// Test years 2012 and 2013 (never used in training): actual vs AI vs baselines
let
    Source = fnGetTable("Backtest"),
    Typed = Table.TransformColumnTypes(Source, {
        {"state", type text}, {"district", type text}, {"year", Int64.Type}, {"actual", type number},
        {"predicted", type number}, {"baseline_last_year", type number}, {"baseline_3yr_avg", type number},
        {"abs_error", type number}, {"actual_level", type text}, {"predicted_level", type text},
        {"special_unit", Int64.Type}, {"level_correct", Int64.Type}}, "en-US"),
    District = Table.TransformColumns(Typed, {{"district", Text.Proper, type text}})
in
    District


// ---------- Query name: ModelMetrics -----------------------------------------
let
    Source = fnGetTable("ModelMetrics"),
    Typed = Table.TransformColumnTypes(Source, {
        {"model", type text}, {"is_ai", Int64.Type}, {"R2", type number}, {"MAE", type number},
        {"RMSE", type number}, {"Accuracy_pct", type number}, {"MAPE_big_pct", type number},
        {"Level_accuracy_pct", type number}, {"Level_within1_pct", type number}}, "en-US")
in
    Typed


// ---------- Query name: FeatureImportance ------------------------------------
let
    Source = fnGetTable("FeatureImportance"),
    Typed = Table.TransformColumnTypes(Source, {{"feature", type text}, {"importance", type number}}, "en-US")
in
    Typed


// ---------- Query name: Alerts -----------------------------------------------
// Simulated SOS alerts recorded by the app (no names, numbers, messages or GPS).
// is_demo = 1 marks synthetic demo rows from "Add 40 demo alerts".
let
    Source = fnGetTable("Alerts"),
    Typed = Table.TransformColumnTypes(Source, {
        {"id", Int64.Type}, {"created_at", type datetime}, {"date", type date}, {"hour", Int64.Type},
        {"trigger", type text}, {"state", type text}, {"district", type text}, {"risk_level", type text},
        {"status", type text}, {"resolved_at", type datetime}, {"is_demo", Int64.Type},
        {"n_messages", Int64.Type}, {"response_minutes", type number}}, "en-US"),
    District = Table.TransformColumns(Typed, {{"district", Text.Proper, type text}}),
    TimeBand = Table.AddColumn(District, "time_band", each
        if [hour] < 6 then "Night (00-06)" else if [hour] < 12 then "Morning (06-12)"
        else if [hour] < 18 then "Afternoon (12-18)" else "Evening (18-24)", type text),
    Resolved = Table.AddColumn(TimeBand, "is_resolved", each if [resolved_at] = null then 0 else 1, Int64.Type)
in
    Resolved
