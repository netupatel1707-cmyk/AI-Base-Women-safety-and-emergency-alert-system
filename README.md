# AI-Based Women Safety and Emergency Alert System (SafeHer AI)

A Flask web app that learns from **13 years of real, structured crime data** (NCRB district-wise crimes against women,
2001–2013, 2.34 million registered cases, 828 police districts) to rate how safe an area is, and combines it with
**emergency tools**: SOS button with GPS location, trusted contacts, a safe-walk check-in timer, a fake-call escape and
India's helplines. Results feed **Power BI Desktop**. SDG 5 · Gender Equality (5.2), SDG 16 · Peace & Justice (16.1),
SDG 11 · Safe cities (11.7).

> **Simulation only.** SOS alerts, messages and calls are recorded in a local database and shown as a "simulated outbox".
> The project contains no code that sends an SMS, e-mail, WhatsApp message or phone call, so the demo can never contact anyone.
> In a real emergency in India, call **112**.

![dashboard](screenshots/dashboard.png)

## What it does
| Page | Purpose |
|---|---|
| **Dashboard** | National trend by crime head, cases per year, AI risk levels for 2014, top districts, state × year heatmap |
| **Safety check** | Pick a state and police district → AI forecast of next year's cases with an 80 % range, risk level, 0–100 safety score, breakdown by crime head, history vs forecasts, safety advice and helplines |
| **SOS** | Big SOS button (or press **S** three times) → 5-second countdown you can cancel → records an alert with browser GPS, your message and area, and shows what would be sent to each contact and to 112. Safe-walk timer (raises a simulated alert if you don't check in). Fake incoming call. |
| **Contacts** | Trusted contacts (name, relation, phone/e-mail, channel), stored locally |
| **Alerts** | Log of simulated alerts, detail page with the outbox, "I'm safe" to resolve; demo alerts for Power BI |
| **Model accuracy** | R², MAE, accuracy, risk-level confusion matrix vs three non-AI baselines; scatter plots; feature importance; biggest misses |
| **Data** | Browse and download the cleaned district data |
| **Power BI** | Live CSV feeds + ZIP export |
| `/api/risk` | JSON, e.g. `/api/risk?state=DELHI&district=SOUTH` |
| `/api/sos` | POST JSON → simulated alert, returns the outbox (always `"sent": false`) |

## The AI
Gradient-boosted decision trees (scikit-learn `HistGradientBoostingRegressor`, absolute-error loss on log cases) forecast
the number of crimes against women each police district will register **next year**, from: its cases in the last
1–4 years, 3-year average, growth and volatility, each of the 7 crime heads (count and share), its share of the state,
and the state and national trend. Seven more models of the same kind forecast each crime head.
The forecast becomes a **risk level** (Low < 100, Moderate 100–299, High 300–599, Very high ≥ 600 cases a year) and a
**safety score** (100 = fewest forecast cases in India, 0 = most).

### Accuracy (`reports/accuracy.txt`)
Trained on forecasts for 2003–2011 (6,263 district-years), tested on forecasts for **2012 and 2013 (1,470 district-years never seen in training)**.

| Model | R² | MAE (cases) | Accuracy (100 − WAPE) | Risk level correct | Within one level |
|---|---|---|---|---|---|
| **AI (this app)** | **0.875** | **72.9** | **79.0 %** | **79.9 %** | **99.9 %** |
| Baseline: same as last year | 0.860 | 76.2 | 78.0 % | 78.2 % | 99.9 % |
| Baseline: average of last 3 years | 0.831 | 87.0 | 74.9 % | 74.9 % | 99.9 % |
| Baseline: straight-line trend | 0.801 | 92.6 | 73.3 % | 76.1 % | 98.9 % |

By year: 2012 R² 0.926, risk level 85.5 % correct; 2013 R² 0.836, 74.4 % correct. In 2013 registered cases jumped
27 % nationally after the December 2012 Delhi case and the Criminal Law (Amendment) Act 2013, a shock no model could
learn from earlier years. Honest reading: next year's numbers depend mostly on this year's, so the AI's edge over
"same as last year" is real but modest; its value is in the risk levels, the crime-head breakdown and the ranges.
Training takes about 15–30 seconds; numbers can differ in the last digit with another scikit-learn version.

## Run it
```bash
# Windows: double-click run.bat (full Command Prompt guide: SETUP-WINDOWS-CMD.md)   macOS/Linux: ./run.sh
pip install -r requirements.txt
python train.py      # trains the models and writes reports/accuracy.txt
python app.py        # open http://127.0.0.1:5000
```
Environment variables: `WS_API_KEY` (protects /api/*), `WS_SECRET_KEY`, `WS_HOST`, `WS_PORT`.
Location sharing works on `http://127.0.0.1` / `localhost`; on other addresses browsers require HTTPS for GPS.

## Power BI Desktop
1. Keep the app running (or use `powerbi/sample-data/`, a ready copy of every table; its Alerts.csv holds synthetic demo alerts only).
2. Paste the queries from `powerbi/power-query.m` (Transform data › Blank Query › Advanced Editor).
3. Add the Years table, relationships and measures from `powerbi/dax-measures.dax`.
4. Build the 4 pages in `powerbi/dashboard-layout.md` (National overview, District risk map, AI model accuracy, SOS alerts).

Feeds: `/api/powerbi/Crimes.csv`, `DistrictYear.csv`, `RiskForecast.csv`, `Backtest.csv`, `ModelMetrics.csv`,
`FeatureImportance.csv`, `Alerts.csv`, `export.zip`. The Alerts feed carries no names, numbers, messages or GPS.

## Data source and licence
National Crime Records Bureau (NCRB), *Crime in India*: district-wise crimes committed against women 2001–2012 and 2013,
Open Government Data Platform India (https://data.gov.in), NDSAP; reuse with attribution under the
**Government Open Data License – India**. See `data/README.md` for columns, file hashes, provenance and cleaning.

## Privacy and safety
* Contacts and alerts live only in `instance/safety.db` on your computer. Delete that file to wipe them.
* Location is read only when the SOS page is open and you allow it in the browser.
* `alerts.py` has a `Notifier` interface with only a `SimulatedNotifier`. Connecting a real SMS/voice gateway would need
  every contact's consent, testing and a legal review, and is deliberately left out.

## Limitations
* The data counts **registered** cases: high numbers can mean more crime, a bigger population or better reporting; low
  numbers can hide under-reporting. Counts are not per-capita rates (no population data per police district).
* District level, yearly, up to 2013. It cannot rate a street, a time of day or today's conditions; the 2014 forecast is
  a demonstration of the method, and newer data should be added for real use.
* Police districts that were split or renamed have short histories and larger errors.

## Project layout
```
app.py            Flask web app (pages, JSON API, Power BI feeds)
safety.py         data cleaning, features, training, forecasts, risk levels
alerts.py         contacts, simulated SOS alerts, safe-walk check-ins (SQLite)
train.py          trains the models and writes reports/accuracy.txt
charts.py         SVG charts (no internet needed)
data/             original NCRB files + README (source, licence, columns, cleaning)
powerbi/          power-query.m, dax-measures.dax, dashboard-layout.md, sample-data/
reports/          accuracy.txt
screenshots/      every page of the app
```
