-- Phase 2, Step 3: monthly KPIs and daily revenue trend
-- Monthly KPIs
WITH users AS (
  SELECT
    FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', event_date)) AS month,
    COUNT(DISTINCT user_pseudo_id)                         AS active_users
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY month
),
sales AS (
  SELECT
    FORMAT_DATE('%Y-%m', event_date) AS month,
    COUNT(*)                         AS orders,
    COUNT(DISTINCT user_pseudo_id)   AS purchasers,
    SUM(revenue_usd)                 AS revenue
  FROM `ecommerce-growth.analytics.purchases_clean`
  GROUP BY month
)
SELECT
  s.month,
  u.active_users,
  s.purchasers,
  s.orders,
  ROUND(s.revenue, 0)                                   AS revenue,
  ROUND(SAFE_DIVIDE(s.revenue, s.orders), 2)            AS aov,
  ROUND(100 * SAFE_DIVIDE(s.purchasers, u.active_users), 2) AS conversion_rate_pct,
  ROUND(SAFE_DIVIDE(s.revenue, u.active_users), 3)      AS revenue_per_user
FROM sales s
JOIN users u USING (month)
ORDER BY s.month;

-- Daily revenue
SELECT
  event_date,
  COUNT(*)                   AS orders,
  ROUND(SUM(revenue_usd), 2) AS revenue
FROM `ecommerce-growth.analytics.purchases_clean`
GROUP BY event_date
ORDER BY event_date;
