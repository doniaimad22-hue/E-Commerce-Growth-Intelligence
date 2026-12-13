# Insights Log

Running log of findings. Each insight states the evidence, the caveat, and the business implication.
Source: Google Merchandise Store GA4 sample (Nov 2020 to Jan 2021), cleaned purchases (4,880 orders, USD 338,345).

## 1. Device performance
- **Evidence:** Conversion rate (purchasing users / users): desktop 1.48%, mobile 1.55%, tablet 1.36%. Revenue share: desktop 58.0%, mobile 40.3%, tablet 1.8%. Average order value: 69.97 / 68.65 / 64.71 USD.
- **Caveat:** The desktop vs mobile difference is within noise (z about 1.4). Tablet has only 85 purchasers. Users on several devices are counted once per device.
- **Implication:** Mobile is not a conversion problem. Device-specific fixes are not the priority.

## 2. Funnel bottlenecks
- **Evidence:** View item to add to cart about 20%; add to cart to begin checkout about 77%; begin checkout to purchase about 41% to 42%. The pattern is the same on every device.
- **Caveat:** About 36% of purchasers have no `add_to_cart` event, so cart-based abandonment is unreliable. Checkout abandonment is used instead.
- **Implication:** The largest controllable loss is at checkout (about 58% of users who begin checkout do not buy), followed by the low add-to-cart rate.

## 3. Seasonality and promotions
- **Evidence:** Revenue Nov 123,669 / Dec 158,166 (+28%) / Jan 56,510 (-64% vs Dec). The best day is Cyber Monday (Nov 30): USD 11,956 from 134 orders, AOV about 89 vs monthly AOV 73. A second wave runs Dec 9 to Dec 16 (about USD 10,000 to 11,000 per day). Black Friday (Nov 27) is not among the top 5 days.
- **Caveat:** Only one season is observed. November revenue includes USD 30,705 (24.8%) from orders recovered with a surrogate key because `transaction_id` was missing. Without them December growth would read about +70% instead of +28%.
- **Implication:** Plan inventory, campaigns and checkout capacity around Cyber Monday and mid-December.

## 4. January drop: partly real, partly a revenue-tracking failure
- **Evidence:** Active users fell 9% vs December, but purchase events fell 51% (2,434 to 1,204), so the decline in purchasing is real. Revenue (-64%) overstates it: 24.9% of January purchase events have zero or null revenue (November 2.7%, December 3.9%), concentrated on Jan 26 to Jan 31 (Jan 28: 64 of 69 purchase events without revenue; Jan 31: 19 of 19). Traffic mix by medium is stable across months (organic 33% to 35%, direct 23%, cpc 4.5% to 4.8%), so this is not a traffic-quality shift.
- **Estimate (not a fact):** If the 232 unrecorded Jan 26 to Jan 31 orders carried revenue at the January AOV (about USD 64), January revenue would be roughly USD 71K instead of 56.5K, about -55% vs December rather than -64%.
- **Caveat:** A checkout anomaly also appears on Jan 22 (906 `begin_checkout` events vs 677 `add_to_cart`). Only one season is observed, so seasonality is a hypothesis, not a finding.
- **Implication:** Revenue and conversion for Jan 26 to Jan 31 are unreliable and are annotated in the dashboard. Purchase events are used as a cross-check for trend comparisons.

## 5. Channel analysis limits
- **Evidence:** About 36% of revenue has a masked source or medium (`(data deleted)` or `<other>`). `shop.googlemerchandisestore.com / referral` (13.2% of revenue) is the store referring to itself, a likely tracking artifact. google / cpc is 2.4% of revenue, but no cost data exists, so ROI cannot be computed.
- **Caveat:** Source and medium here describe first user acquisition, not the session that purchased.
- **Implication:** Channel analysis is directional only.

## 6. Add-to-cart tracking gap
- **Evidence:** `add_to_cart` events are near zero on 21 days in November (Nov 1 to 16 and Nov 20 to 24), while `begin_checkout` events are normal. This explains why about 36% of purchasers have no add-to-cart event.
- **Implication:** The view-to-cart rate (about 20%) is understated, so it is not used as a headline metric. Device comparison and checkout loss are unaffected. A December-only user-level funnel is planned.
