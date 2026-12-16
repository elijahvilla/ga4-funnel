# Memo: where to put the next marketing dollar

To: Google Merchandise Store marketing. Data: GA4 export from Nov 1, 2020 to Jan 31, 2021, with 4.30M events, 360,129 sessions, 270,154 users and $362,165 revenue. Method: BigQuery SQL in `sql/`.

## Bottom line

Scale organic search for volume and external referral partners for efficiency. Fix paid search before it gets more budget. Fix referral tracking before you trust any channel report, because the store's own domain is credited as a referral source.

## Channel scorecard

| Channel | Users | Conv. rate | Revenue | Rev. share | Rev / user | AOV |
|---|---:|---:|---:|---:|---:|---:|
| Organic Search | 112,358 | 1.10% | $104,007 | 28.7% | $0.93 | $66.16 |
| Referral, external sites | 32,879 | 1.36% | $37,000 | 10.2% | $1.13 | $66.43 |
| Referral, store's own domain (tracking error) | 26,065 | 2.03% | $46,521 | 12.8% | $1.78 | $66.36 |
| Direct | 75,951 | 1.29% | $79,650 | 22.0% | $1.05 | $63.67 |
| Paid Search (google / cpc) | 15,528 | 0.98% | $9,056 | 2.5% | $0.58 | $54.55 |
| Obfuscated / unknown | 65,309 | 1.62% | $85,931 | 23.7% | $1.32 | $59.47 |
| All sessions | 270,154 | 1.35% | $362,165 | | $1.34 | $63.63 |

Conversion rate is sessions with a purchase divided by sessions. The two referral rows split the Referral channel, which has 55,495 distinct users. A few thousand users appear in both rows.

## Recommendations

1. Scale organic search. It is the largest revenue source at 28.7%, and its $66.16 AOV is among the highest. Its 1.10% conversion rate is below average, so the next step is product-page and category content aimed at buyers, not more top-of-funnel traffic.
2. Scale external referral partners. At 1.36% conversion and $1.13 revenue per user, they beat organic and paid search on both measures. Find the top referring sites, whose names are obfuscated in this sample, and expand affiliate and partner placements.
3. Fix paid search before you scale it. It is last on every measure: 0.98% conversion, $0.58 revenue per user, and the lowest AOV at $54.55. Its funnel leaks most at the product page. Only 17.8% of paid sessions that view an item add it to the cart, the lowest of any channel. Test landing pages and tighten keyword targeting. This data has no spend, so get ROAS or CPA before you cut the channel.
4. Fix tracking. `shop.googlemerchandisestore.com` appears as a referral source with $46,521, or 12.8% of revenue. The store is referring to itself, which usually means a missing referral exclusion or a cross-domain checkout. It takes credit from the channels that brought those users in.

## Funnel

Of 360,129 sessions, 21.4% view a product, 4.2% add to cart, 1.65% begin checkout, and 0.79% purchase in the same session.

The biggest leak is between the product page and the cart. 80.3% of sessions that view a product don't add it. Every channel shows this, with view-to-cart rates of 17.8% to 21.1%.

Many purchases cross sessions. 4,848 sessions include a purchase, but only 2,848 go through view, cart and checkout in that same session. 11,106 sessions begin checkout, but only 5,959 of them also added to cart in that session. Shoppers build a cart and come back to buy, so session-level funnels undercount conversion paths. User-level attribution would fix that.

## Timing

The weeks of Nov 16 to Dec 14 produced 65.2% of revenue. Conversion peaked at 1.99% the week of Dec 7 and fell to 0.56% by the week of Jan 4, after shipping cutoffs. Put budget into the pre-holiday window and pull back from Dec 21 to mid-January. Conversion recovered to 1.36% the week of Jan 18.

## Limits

Google obfuscated this sample. 23.7% of revenue sits behind `<Other>` or `(data deleted)` sources, and revenue figures are altered, so read the results as comparisons between channels. The data has no cost, so "scale" here means conversion and revenue efficiency, not ROAS. The window covers one holiday season. See `docs/methodology.md`.
