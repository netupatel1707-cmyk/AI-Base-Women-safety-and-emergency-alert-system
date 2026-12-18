# AI Women Safety & Emergency Alert System – Power BI dashboard layout

Four report pages. Colours: Low `#2E9E4F`, Moderate `#C99A00`, High `#E07A1F`, Very high `#D64545`, brand `#B4236B`.

Slicers on pages 1 and 2 (View › Sync slicers): **Years[Year]**, **Crimes[state]**, **Crimes[crime_head]**, **Crimes[unit_type]**.

## Page 1 – National overview (2001–2013)
| Visual | Fields |
|---|---|
| 5 Cards (top row) | `Total Cases`, `Rape Cases`, `Cruelty Cases`, `Change Since 2001 %`, `Districts Reporting` |
| Line chart | X: `Years[Year]`; Y: `Total Cases`; Legend: `Crimes[crime_head]` |
| Clustered column | X: `Years[Year]`; Y: `Total Cases`; tooltip `YoY Change %` (note the +27 % jump in 2013) |
| Donut | Legend: `Crimes[crime_head]`; Values: `Total Cases` |
| Bar chart (top 10) | Y: `Crimes[state]`; X: `Total Cases`; Filters › Top N = 10 by `Total Cases` |

## Page 2 – District risk map (AI forecast for 2014)
* **Filled map or Map**: Location `RiskForecast[map_location]`, Size `RiskForecast[forecast]`, Bubble colour › fx › Field value `Risk Colour`. (Turn on Map visuals in File › Options › Security if Power BI asks.)
* Cards: `Very High Risk Districts`, `High or Very High Districts`, `Avg Safety Score`, `Forecast Change %`.
* Table: `state`, `district`, `cases_last_year`, `forecast`, `low`, `high`, `level`, `safety_score` – background colour of `level` by `Risk Colour`; sort by `forecast` descending. Filter `special_unit = 0`.
* Stacked bar: Y `RiskForecast[state]`, X count of `district`, Legend `RiskForecast[level]` (sort legend by `level_order`).
* Slicer: `RiskForecast[state]`.

## Page 3 – AI model accuracy (forecasts for 2012 and 2013, never seen in training)
* Table from **ModelMetrics**: `model`, `R2`, `MAE`, `Accuracy_pct`, `Level_accuracy_pct`, `Level_within1_pct` (data bars on `Level_accuracy_pct`).
* Cards: `AI Accuracy %`, `Baseline Accuracy %`, `AI Gain vs Baseline (pts)`, `Risk Level Correct %`, `R2 (AI)`.
* Scatter: Details `Backtest[district]`, X `Actual (test)`, Y `Predicted (AI)`, Legend `Backtest[year]` (add a trend line in Analytics).
* Matrix (confusion): Rows `Backtest[actual_level]`, Columns `Backtest[predicted_level]`, Values count of `district`.
* Bar chart from **FeatureImportance**: Y `feature`, X `importance` (top 12).

## Page 4 – SOS alerts (simulated)
Put a text box at the top: *“Alerts are simulated test records. Demo rows (is_demo = 1) are synthetic.”*
* Cards: `Alerts`, `Real-test Alerts`, `Resolved %`, `Avg Response (min)`, `Open Alerts`.
* Column chart: X `Alerts[hour]`, Y `Alerts`.
* Donut: Legend `Alerts[trigger]`, Values `Alerts`.
* Stacked bar: Y `Alerts[state]`, X `Alerts`, Legend `Alerts[risk_level]`.
* Line chart: X `Alerts[date]`, Y `Alerts`.
* Slicer: `Alerts[is_demo]` (0 = your own tests, 1 = demo data).

## Refresh
* Live: Home › Refresh pulls the latest data, forecasts and alert log from the running Flask app.
* Offline: set `UseCsvFolder = true`; `powerbi\sample-data` has a ready copy of every table (its Alerts.csv holds only synthetic demo alerts).
* Power BI Service: publish, install the on-premises data gateway on the PC that runs the app, and set a refresh schedule.
