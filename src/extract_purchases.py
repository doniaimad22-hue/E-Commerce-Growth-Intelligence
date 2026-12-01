"""Pull purchase events from the GA4 sample dataset into a local CSV for the Pandas cleaning phase.

Setup (once):
    gcloud auth application-default login
    set PROJECT_ID below to your own Google Cloud project (the BigQuery Sandbox one).
"""
from pathlib import Path
from google.cloud import bigquery

PROJECT_ID = "YOUR_PROJECT_ID"  # <-- change this
OUT = Path("data/sample_data/purchases.csv")

QUERY = """
SELECT
  PARSE_DATE('%Y%m%d', event_date)       AS event_date,
  TIMESTAMP_MICROS(event_timestamp)      AS event_ts,
  user_pseudo_id,
  ecommerce.transaction_id               AS transaction_id,
  ecommerce.purchase_revenue_in_usd      AS revenue_usd,
  device.category                        AS device_category,
  traffic_source.source                  AS source,
  traffic_source.medium                  AS medium,
  geo.country                            AS country
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
"""

if __name__ == "__main__":
    client = bigquery.Client(project=PROJECT_ID)
    df = client.query(QUERY).to_dataframe()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(OUT, index=False)
    print(f"Saved {len(df):,} rows to {OUT}")
