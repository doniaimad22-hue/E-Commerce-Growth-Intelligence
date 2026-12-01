-- Phase 2, Step 1: build the cleaned purchases table in BigQuery (same rules as the Python cleaning)
CREATE SCHEMA IF NOT EXISTS `ecommerce-growth.analytics`;

CREATE OR REPLACE TABLE `ecommerce-growth.analytics.purchases_clean` AS
WITH purchases_raw AS (
  SELECT
    PARSE_DATE('%Y%m%d', event_date)   AS event_date,
    TIMESTAMP_MICROS(event_timestamp)  AS event_ts,
    user_pseudo_id,
    ecommerce.transaction_id           AS transaction_id,
    ecommerce.purchase_revenue_in_usd  AS revenue_usd,
    LOWER(IFNULL(device.category, 'unknown'))        AS device_category,
    CASE WHEN LOWER(IFNULL(traffic_source.source, '')) IN ('', '(not set)') THEN 'unknown'
         WHEN LOWER(traffic_source.source) = '(none)' THEN 'direct'
         ELSE LOWER(traffic_source.source) END       AS source,
    CASE WHEN LOWER(IFNULL(traffic_source.medium, '')) IN ('', '(not set)') THEN 'unknown'
         WHEN LOWER(traffic_source.medium) = '(none)' THEN 'direct'
         ELSE LOWER(traffic_source.medium) END       AS medium,
    CASE WHEN LOWER(IFNULL(geo.country, '')) IN ('', '(not set)') THEN 'unknown'
         ELSE LOWER(geo.country) END                 AS country
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
    AND IFNULL(ecommerce.purchase_revenue_in_usd, 0) > 0          -- rule 1
),
keyed AS (
  SELECT *,
    IF(transaction_id IS NULL OR transaction_id = '(not set)',     -- rule 2
       CONCAT('sur_', user_pseudo_id, '_', CAST(UNIX_MICROS(event_ts) AS STRING)),
       transaction_id) AS tx_key
  FROM purchases_raw
),
dedup AS (                                                         -- rule 3
  SELECT * FROM keyed
  WHERE TRUE
  QUALIFY ROW_NUMBER() OVER (PARTITION BY tx_key ORDER BY event_ts) = 1
),
gaps AS (
  SELECT *,
    TIMESTAMP_DIFF(
      event_ts,
      LAG(event_ts) OVER (PARTITION BY user_pseudo_id, CAST(revenue_usd AS STRING) ORDER BY event_ts),
      SECOND) AS gap_sec
  FROM dedup
)
SELECT * EXCEPT (gap_sec)
FROM gaps
WHERE NOT (STARTS_WITH(tx_key, 'sur_') AND IFNULL(gap_sec, 999999) < 600);          -- rule 4

-- Validation: should match Python (4,880 rows | 338,345 USD | AOV 69.33 | 4,055 users)
SELECT
  COUNT(*)                        AS purchase_rows,
  ROUND(SUM(revenue_usd), 2)      AS total_revenue,
  ROUND(AVG(revenue_usd), 2)      AS avg_order_value,
  COUNT(DISTINCT user_pseudo_id)  AS purchasing_users
FROM `ecommerce-growth.analytics.purchases_clean`;

-- Revenue by device
SELECT
  device_category,
  COUNT(*)                                          AS orders,
  ROUND(SUM(revenue_usd), 2)                        AS revenue,
  ROUND(AVG(revenue_usd), 2)                        AS aov,
  ROUND(100 * SUM(revenue_usd) / SUM(SUM(revenue_usd)) OVER (), 1) AS pct_revenue
FROM `ecommerce-growth.analytics.purchases_clean`
GROUP BY device_category
ORDER BY revenue DESC;

-- Revenue by source / medium (top 15)
SELECT
  source, medium,
  COUNT(*)                   AS orders,
  ROUND(SUM(revenue_usd), 2) AS revenue,
  ROUND(AVG(revenue_usd), 2) AS aov
FROM `ecommerce-growth.analytics.purchases_clean`
GROUP BY source, medium
ORDER BY revenue DESC
LIMIT 15;
