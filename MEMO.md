# Memo: where to put the next marketing dollar

**To:** Google Merchandise Store marketing · **Data:** GA4 export, Nov 1 2020 – Jan 31 2021 (4.30M events, 360,129 sessions, 270,154 users, $362,165 revenue) · **Method:** BigQuery SQL, see `sql/`

## Bottom line
Scale **organic search** (for volume) and **external referral partners** (for efficiency). Fix **paid search** before it gets more budget. Fix **referral tracking** before trusting any channel report, because the store's own domain is being credited as a referral source.

## Channel scorecard
| Channel | Users | Conv. rate | Revenue | Rev. share | Rev / user | AOV |
|---|---:|---:|---:|---:|---:|---:|
| Organic Search | 112,358 | 1.10% | $104,007 | 28.7% | $0.93 | $66.16 |
| Referral, external sites | 32,879 | 1.36% | $37,000 | 10.2% | $1.13 | $66.43 |
| Referral, store's own domain ⚠ | 26,065 | 2.03% | $46,521 | 12.8% | $1.78 | $66.36 |
| Direct | 75,951 | 1.29% | $79,650 | 22.0% | $1.05 | $63.67 |
| Paid Search (google / cpc) | 15,528 | 0.98% | $9,056 | 2.5% | $0.58 | $54.55 |
| Obfuscated / unknown | 65,309 | 1.62% | $85,931 | 23.7% | $1.32 | $59.47 |
| **All sessions** | **270,154** | **1.35%** | **$362,165** | | **$1.34** | **$63.63** |

Conv. rate = sessions with a purchase ÷ sessions. The two referral rows split the Referral channel (55,495 distinct users; a few thousand users show up in both rows).

## Recommendations
1. **Scale organic search.** It's the largest revenue source (28.7%), and its AOV ($66.16) is among the highest. Its conversion rate (1.10%) is below average, so the next step is product-page and category content aimed at buyers, not more top-of-funnel traffic.
2. **Scale external referral partners.** At 1.36% conversion and $1.13 revenue per user, they beat organic and paid search on both measures. Find the top referring sites (the names are obfuscated in this sample) and expand affiliate and partner placements.
3. **Fix paid search before scaling it.** It's last on every measure: 0.98% conversion, $0.58 revenue per user (about half of external referral's), and the lowest AOV at $54.55. Its funnel leaks most at the product page: only 17.8% of paid sessions that view an item add it to the cart, the lowest of any channel. Test landing pages and tighten keyword targeting. This data has no spend, so ROAS or CPA is needed before cutting the channel.
4. **Fix tracking.** `shop.googlemerchandisestore.com` shows up as a referral source with $46,521 (12.8% of revenue). That's the store referring to itself, usually caused by a missing referral exclusion or a cross-domain checkout. It takes credit away from the channels that actually brought those users in.

## Funnel
360,129 sessions → **21.4%** view a product → **4.2%** add to cart → **1.65%** begin checkout → **0.79%** purchase in the same session (closed funnel).
- **The biggest leak is product page → cart:** 80.3% of sessions that view a product don't add it. That's true in every channel (17.8–21.1% view-to-cart).
- **Many purchases cross sessions:** 4,848 sessions include a purchase, but only 2,848 hit view → cart → checkout in that same session. And 11,106 sessions begin checkout, while only 5,959 also added to cart in that session. Shoppers build a cart and come back to buy, so session-level funnels undercount conversion paths. That's an argument for user-level attribution.

## Timing
Mid-November to mid-December (weeks of Nov 16 – Dec 14) produced **65.2% of revenue**. Conversion peaked at **1.99%** the week of Dec 7, then fell to **0.56%** by the week of Jan 4, after shipping cutoffs. Front-load budget into the pre-holiday window and pull back from Dec 21 to mid-January. Conversion recovered to 1.36% the week of Jan 18.

## Limits
Google obfuscated this sample: 23.7% of revenue sits behind `<Other>`/`(data deleted)` sources, and revenue figures are altered. Read the results as relative comparisons. There's no cost data, so "scale" here means conversion and revenue efficiency, not ROAS. The window is one holiday season. See `docs/methodology.md`.
