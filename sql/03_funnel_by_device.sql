-- Phase 2, Step 2: user-level funnel and conversion by device
-- Note: a user who browsed on two devices is counted once per device.
-- Note: about 36% of purchasers have no add_to_cart event (tracking gap), so
-- cart_to_purchase_pct understates the real cart conversion. Use checkout-based abandonment.
WITH user_device AS (
  SELECT
    user_pseudo_id,
    LOWER(IFNULL(device.category, 'unknown')) AS device_category,
    LOGICAL_OR(event_name = 'view_item')      AS vi,
    LOGICAL_OR(event_name = 'add_to_cart')    AS atc,
    LOGICAL_OR(event_name = 'begin_checkout') AS bc,
    LOGICAL_OR(event_name = 'purchase' AND IFNULL(ecommerce.purchase_revenue_in_usd, 0) > 0) AS p
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id, device_category
)
SELECT
  device_category,
  COUNT(*)                                                        AS users,
  COUNTIF(vi)                                                     AS view_item,
  COUNTIF(atc)                                                    AS add_to_cart,
  COUNTIF(bc)                                                     AS begin_checkout,
  COUNTIF(p)                                                      AS purchasers,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(p), COUNT(*)), 2)               AS conversion_rate_pct,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(atc), COUNTIF(vi)), 1)          AS view_to_cart_pct,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(bc AND p), COUNTIF(bc)), 1)     AS checkout_to_purchase_pct
FROM user_device
GROUP BY device_category
ORDER BY users DESC;
