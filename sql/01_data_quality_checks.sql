-- Q1: Date coverage and basic volume
SELECT
  MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_date,
  MAX(PARSE_DATE('%Y%m%d', event_date)) AS last_date,
  COUNT(*)                              AS total_events,
  COUNT(DISTINCT user_pseudo_id)        AS total_users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';

-- Q2: Missing values in key columns
SELECT
  COUNTIF(user_pseudo_id IS NULL)  AS null_user_id,
  COUNTIF(event_name IS NULL)      AS null_event_name,
  COUNTIF(device.category IS NULL) AS null_device
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';

-- Q3: Purchase events quality (missing / zero revenue, missing transaction id)
SELECT
  COUNT(*)                                                      AS purchase_events,
  COUNTIF(ecommerce.transaction_id IS NULL
          OR ecommerce.transaction_id = '(not set)')            AS missing_transaction_id,
  COUNTIF(ecommerce.purchase_revenue_in_usd IS NULL)            AS null_revenue,
  COUNTIF(ecommerce.purchase_revenue_in_usd = 0)                AS zero_revenue
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase';

-- Q4: Duplicate transaction ids
SELECT
  ecommerce.transaction_id AS transaction_id,
  COUNT(*)                 AS n
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
  AND ecommerce.transaction_id IS NOT NULL
GROUP BY transaction_id
HAVING COUNT(*) > 1
ORDER BY n DESC
LIMIT 50;
