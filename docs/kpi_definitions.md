# KPI Definitions

All KPIs use the cleaned purchases table (`analytics.purchases_clean`, 4,880 orders, USD 338,345) unless stated otherwise. See `data_quality_report.md` for the cleaning rules.

| KPI | Definition | Notes |
|---|---|---|
| Total Revenue | SUM(revenue_usd) over cleaned purchases | Jan 26 to Jan 31, 2021 is affected by a revenue-recording failure |
| Total Purchases (orders) | COUNT of cleaned purchase rows (one per transaction key) | Includes orders recovered with a surrogate key |
| Active Users | COUNT(DISTINCT user_pseudo_id) | Over the period or month analysed |
| Conversion Rate | Purchasing users (revenue > 0) / Active users | Computed per device or per month as needed |
| Average Order Value | Total Revenue / Total Purchases | |
| Checkout Abandonment Rate | 1 - (users with begin_checkout who purchased / users with begin_checkout) | Replaces cart abandonment: about 36% of purchasers have no `add_to_cart` event, so a cart-based rate is unreliable |
| Returning Customer Rate | Purchasers with 2 or more distinct purchase days / All purchasers | Limited: most users in this sample are first-time visitors |
| Revenue per User | Total Revenue / Active Users | |

## Definition decisions
- Purchases with null or zero revenue are excluded from revenue and conversion.
- Orders without a valid `transaction_id` but with revenue are kept using a surrogate key (user + timestamp).
- Source and medium describe first user acquisition, not the session of the purchase.
