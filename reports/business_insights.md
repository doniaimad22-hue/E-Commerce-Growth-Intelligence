# E-Commerce Growth Intelligence: Business Insights

**Business question:** How can an e-commerce company increase revenue by understanding customer behavior and improving its conversion rate?
**Data:** Google Merchandise Store, GA4 obfuscated sample (Nov 1, 2020 to Jan 31, 2021). Public demo data, not current operational data.
**Scope:** 270,154 active users, 4,880 cleaned orders, USD 338,345 revenue, USD 69.33 average order value, 1.50% user conversion (4,055 purchasing users).

## Executive summary
The store converts 1.5% of visitors, and the biggest controllable loss is at checkout: about 58% of users who begin checkout do not purchase. Device is not the problem (mobile converts as well as desktop). Revenue is highly seasonal, peaking on Cyber Monday and in mid-December. The apparent collapse in January is only partly real: part of it is a revenue-tracking failure at the end of the month. Several tracking gaps also limit what the data can prove.

## Key findings

**1. Checkout is the largest controllable leak.** Across the period, about 20% of users who viewed a product added it to the cart, about 77% of those began checkout, and only about 41% to 42% of users who began checkout purchased. The pattern is the same on every device. (The add-to-cart step is understated because cart events were not tracked for most of November.)

**2. Mobile is not underperforming.** Conversion: desktop 1.48%, mobile 1.55%, tablet 1.36%. Revenue share: desktop 58.0%, mobile 40.3%, tablet 1.8%. The desktop vs mobile gap is within statistical noise. Average order value is similar (USD 69.97 vs 68.65).

**3. Demand peaks on specific days.** December revenue (USD 158,166) was 28% above November (USD 123,669). Cyber Monday (Nov 30) was the best day: USD 11,956 from 134 orders at an average order value of about USD 89, well above the monthly average. A second wave ran Dec 9 to Dec 16 at roughly USD 10,000 to 11,000 per day, followed by a drop after Dec 20.

**4. January: a real decline, but overstated.** Active users fell 9% vs December while purchase events fell 51%, so purchasing genuinely declined. Reported revenue fell 64%, but 25% of January purchase events carry no revenue, concentrated on Jan 26 to Jan 31. If those orders had recorded revenue at the January average, revenue would be about USD 71K (about 55% below December). This is an estimate, not a fact. The cause of the real decline is not established (one season only, so seasonality is a hypothesis).

**5. Channel analysis is directional only.** About 36% of revenue has a masked source or medium. Google organic (26.6%) and direct (22%) lead among the visible sources. Google CPC accounts for 2.4% of revenue, but no cost data exists, so return on ad spend cannot be computed. Source and medium describe first user acquisition, not the session that purchased.

## Recommendations (in priority order)
1. **Reduce checkout abandonment.** Test guest checkout, fewer form steps, clearer shipping costs and more payment options. Illustrative arithmetic: each additional percentage point of checkout-to-purchase conversion is about 97 extra purchasers, or roughly USD 6.7K over this period at the current average order value (about 2% of revenue).
2. **Prepare for peak days.** Plan campaigns, inventory and site capacity around Cyber Monday and Dec 9 to Dec 16. Consider bundles to lift average order value, since order value is highest on promotion days.
3. **Investigate and address the January drop.** First fix revenue tracking, then test post-holiday offers and re-engagement for December buyers.
4. **Fix measurement gaps.** Make `transaction_id`, revenue and `add_to_cart` events reliable, and track ad cost with consistent UTM tagging, so funnel and channel analysis can support spending decisions.

## Data quality notes
Cleaning removed 450 purchase events with no revenue and 335 duplicate transactions, and 27 near-duplicates. 456 orders (USD 31,817 before near-duplicate removal) lacked a transaction id; they were kept with a surrogate key, because dropping them would have understated November revenue by about 25%. Revenue recording failed on Jan 26 to Jan 31, 2021, and add-to-cart events are missing for much of November. Full details are in `docs/data_quality_report.md`.

## Limitations and next steps
- Single demo dataset covering three months: no year-over-year view.
- The funnel is user-level for the full period. A December-only user-level funnel (when cart tracking is reliable) is the natural next analysis.
- With first-party cost and CRM data, the next step would be channel ROI and a repeat-purchase (cohort) analysis.

*Tools: BigQuery SQL, Python (Pandas), Power BI, interactive web dashboard. Code and queries are in this repository.*
