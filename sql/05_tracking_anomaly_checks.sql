-- Phase 2, Step 4: tracking anomaly checks

-- (A) Share of purchase events without revenue, by month
SELECT
  FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', event_date)) AS month,
  COUNT(*) AS purchase_events,
  COUNTIF(IFNULL(ecommerce.purchase_revenue_in_usd, 0) = 0) AS zero_or_null_revenue,
  COUNTIF(ecommerce.transaction_id IS NULL OR ecommerce.transaction_id = '(not set)') AS no_valid_tx,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(IFNULL(ecommerce.purchase_revenue_in_usd, 0) = 0), COUNT(*)), 1) AS pct_zero_revenue
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
GROUP BY month
ORDER BY month;

-- (B) Daily: raw purchase events vs cleaned orders
WITH raw AS (
  SELECT PARSE_DATE('%Y%m%d', event_date) AS d,
         COUNT(*) AS purchase_events,
         COUNTIF(IFNULL(ecommerce.purchase_revenue_in_usd, 0) = 0) AS zero_or_null_revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201215' AND '20210131' AND event_name = 'purchase'
  GROUP BY d
),
clean AS (
  SELECT event_date AS d, COUNT(*) AS clean_orders, ROUND(SUM(revenue_usd)) AS revenue
  FROM `ecommerce-growth.analytics.purchases_clean`
  GROUP BY d
)
SELECT r.d, r.purchase_events, r.zero_or_null_revenue, c.clean_orders, c.revenue
FROM raw r LEFT JOIN clean c USING (d)
ORDER BY r.d;
