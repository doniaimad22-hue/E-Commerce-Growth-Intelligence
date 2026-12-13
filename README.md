# E-Commerce Growth Intelligence

> Turning event-level e-commerce data into growth recommendations: funnel, conversion, channels, and customer behavior.

![Executive overview dashboard](dashboard/dashboard_overview.png)

## Business Question
How can an e-commerce company increase revenue by understanding customer behavior and improving its conversion rate?

## Headline results
| Metric | Value |
|---|---|
| Revenue | USD 338,345 |
| Orders | 4,880 |
| Average order value | USD 69.33 |
| Purchasing users | 4,055 |
| User conversion | 1.50% |

## Key Insights
- Mobile converts as well as desktop (1.55% vs 1.48%): device is not the main problem.
- The largest controllable loss is at checkout: about 58% of users who begin checkout do not buy.
- Peak days: Cyber Monday (Nov 30) and Dec 9 to Dec 16. December revenue was 28% above November.
- The January drop is partly real (purchase events -51% vs December) and partly a revenue-tracking failure on Jan 26 to Jan 31.
- About 36% of revenue has a masked source, so channel analysis is directional only.

## Recommendations
1. Reduce checkout abandonment (guest checkout, fewer steps, clearer shipping costs).
2. Prepare campaigns, inventory and capacity for Cyber Monday and mid-December.
3. Fix revenue and cart tracking, then investigate the January decline.
4. Track ad cost with consistent UTM tagging to enable ROI analysis.

Read the full write-up: [`reports/business_insights.md`](reports/business_insights.md)

## Data
Google Merchandise Store, GA4 obfuscated sample dataset (Nov 2020 to Jan 2021), via BigQuery:
`bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

> This is a public demo dataset, not recent operational data.

## Tech Stack
BigQuery (SQL) | Python (Pandas) | Power BI | Interactive web dashboard

## Project Phases
- [x] 0. Setup
- [x] 1. Data cleaning & preparation
- [x] 2. SQL analytics
- [x] 3. Business analysis
- [x] 4. Power BI dashboard
- [x] 5. Interactive web dashboard
- [ ] 6. December-only funnel (planned)

## Dashboards
- Power BI: `dashboard/ecommerce_dashboard.pbix` (theme: `dashboard/ecommerce_teal_theme.json`)
- Interactive web dashboard: [Open the live dashboard](https://doniaimad22-hue.github.io/E-Commerce-Growth-Intelligence/)

## Repository Structure
- `sql/`: BigQuery queries (cleaned table, funnel by device, monthly KPIs, anomaly checks)
- `notebooks/`: Colab notebook (exploration and cleaning)
- `docs/`: KPI definitions, data quality report, insights log
- `dashboard/`: Power BI file, theme, and screenshot
- `reports/`: business insights report
- `src/`: extraction script
- `data/sample_data/`: cleaned sample data for the dashboard
