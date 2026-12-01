# Data Quality Report

**Project:** E-Commerce Growth Intelligence
**Dataset:** Google Merchandise Store, GA4 obfuscated sample (Nov 1, 2020 to Jan 31, 2021)
**Scope of this report:** `purchase` events (the basis for revenue, orders, AOV and conversion KPIs)

## 1. Summary

| Metric | Raw | After cleaning |
|---|---|---|
| Purchase events (rows) | 5,692 | 4,880 |
| Unique purchasing users | 4,419 | 4,055 |
| Total revenue (USD) | n/a | 338,345 |
| Average order value (USD) | n/a | 69.33 |

## 2. Issues found

| # | Issue | Rows affected | Action | Rows removed |
|---|---|---|---|---|
| 1 | `transaction_id` missing or `(not set)` (883 `(not set)`, 23 null) | 906 | Split by revenue (see below) | 450 |
| 2 | Missing or zero `purchase_revenue_in_usd` (all within issue 1) | 450 | Removed: incomplete events with no monetary value | 450 |
| 3 | Rows without a valid `transaction_id` but with revenue | 456 (USD 31,817) | **Kept**, with a surrogate key `user_pseudo_id + event_timestamp` | 0 |
| 4 | Duplicate `transaction_id` | 335 | Kept the first occurrence by timestamp | 335 |
| 5 | Near-duplicate surrogate-keyed rows (same user and revenue within 10 minutes, USD 1,112) | 27 | Removed as likely repeated firing of the same event | 27 |

### Decision log: why the 456 rows were kept
- A first cleaning pass removed all 906 rows lacking a valid `transaction_id`.
- A check showed none of those rows matched a valid purchase (same user, same revenue, same day), so they are not duplicates of existing orders.
- They carry USD 31,817 (about 9% of final revenue). After near-duplicate removal, 429 such rows (USD 30,705) remain. Dropping them would have understated revenue and distorted AOV and conversion.
- Rows in this group with null or zero revenue (450) were removed as incomplete events.

## 3. Sensitivity of the revenue figure

| Scenario | Revenue (USD) |
|---|---|
| Strict: only rows with a valid `transaction_id` | 307,640 |
| Final: strict + surrogate-keyed rows with revenue (after near-duplicate removal) | 338,345 |

Reported revenue is the final figure. The strict figure is the conservative lower bound.

## 4. Outliers
In the first cleaning run, the maximum order value was USD 1,530 against a 99th percentile of USD 375.5. These are plausible large baskets and were retained.

## 5. Dataset limitations
- This is a demo dataset with obfuscated user ids, not recent operational data.
- Almost all users are first-time visitors (about 257K `first_visit` users out of about 267K `session_start` users), so returning-customer analysis is limited.
- `begin_checkout` and `add_shipping_info` have almost identical user counts (9,715 vs 9,714), which suggests they fire together. The funnel treats them with caution.
- `view_item_list` is nearly empty (71 events) and is not used.

## 6. KPI definition impact
- Conversion rate counts only purchases with revenue above zero.
- Orders = distinct final transaction keys (`transaction_id_clean`).

## 7. Verification checks (closed)
- Duplicated `transaction_id` values with revenue above zero: 326. Of these, 15 have different revenue between copies. The maximum possible revenue impact of keeping the first copy is USD 892 (0.26% of revenue). Some of these may be distinct orders sharing an id rather than wrong copies. Accepted as a documented upper bound on error.
- Surrogate-keyed rows repeating the same user and revenue within 10 minutes: 27 (USD 1,112). Removed.

## 8. Tracking anomalies found during analysis

### 8.1 Missing `transaction_id` is concentrated in November
| Month | Purchase events | Zero/null revenue | No valid transaction_id |
|---|---|---|---|
| 2020-11 | 2,054 | 56 | 512 |
| 2020-12 | 2,434 | 94 | 94 |
| 2021-01 | 1,204 | 300 | 300 |

In December and January the events without a transaction id are the ones without revenue (broken events). In November about 456 of the 512 carry revenue, which is why the surrogate key was needed. Without it, November revenue would be understated by about 25%.

### 8.2 Revenue recording failure, Jan 26 to Jan 31, 2021
Purchase events continue (19 to 69 per day) but revenue is missing: 33 of 55 events on Jan 26, 64 of 69 on Jan 28, 19 of 19 on Jan 31. Revenue and conversion for these days are unreliable and flagged in the dashboard.

### 8.3 Other
- Jan 22, 2021: 906 `begin_checkout` events vs 677 `add_to_cart`, an unusual spike worth treating with caution.
