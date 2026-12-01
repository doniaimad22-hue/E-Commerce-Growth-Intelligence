# E-Commerce Growth Intelligence

> Turning event-level e-commerce data into growth recommendations: funnel, conversion, channels, and customer behavior.

## Business Question
How can an e-commerce company increase revenue by understanding customer behavior and improving its conversion rate?

## Data
Google Merchandise Store, GA4 obfuscated sample dataset (Nov 2020 - Jan 2021), accessed via BigQuery:
`bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

> Note: this is a public demo dataset, not recent operational data.

## Tech Stack
BigQuery (SQL) | Python (Pandas) | Power BI | Streamlit + Plotly

## Project Phases
- [x] 0. Setup
- [x] 1. Data cleaning & preparation
- [ ] 2. SQL analytics (in progress)
- [ ] 3. Business analysis
- [ ] 4. Power BI dashboard
- [ ] 5. Streamlit app

## Key Insights (so far)
- Mobile converts as well as desktop (1.55% vs 1.48%): device is not the main problem.
- The biggest controllable loss is at checkout (about 58% of users who begin checkout do not buy).
- Peak days: Cyber Monday (Nov 30) and Dec 9 to Dec 16.
- A revenue-recording failure at the end of January 2021 makes the apparent January collapse partly a data issue.

Full details: `docs/insights_log.md` and `docs/data_quality_report.md`.

## Recommendations
_(to be filled at the end)_

## Repository Structure
- `sql/`: BigQuery queries (cleaned table, funnel by device, monthly KPIs, anomaly checks)
- `notebooks/`: Colab notebook (exploration and cleaning)
- `docs/`: KPI definitions, data quality report, insights log
- `src/`: extraction script
- `dashboard/`, `app/`, `reports/`: coming in the next phases
