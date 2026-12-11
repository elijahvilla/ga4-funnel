# Methodology and limits

## Sessionizing
GA4's BigQuery export is one row per event, so there's no session table. A session is identified by `user_pseudo_id` + the `ga_session_id` event parameter. Events missing `ga_session_id` are dropped and counted in the profile.

## Funnel
Steps: session → `view_item` → `add_to_cart` → `begin_checkout` → `purchase`.

- **Closed funnel** (the main view): a session counts at a step only if it also hit every earlier step. That's how a funnel chart is normally read.
- **Open funnel**: a session counts at a step if it ever hit it. Some sessions skip tracked steps, for example a purchase without a tracked `view_item`, so the open count can be higher than the closed count. The difference is a tracking-quality signal in its own right.

## Attribution: read this before you trust a channel number
`traffic_source.source/medium/name` in the GA4 export is the **user's first-touch acquisition source**. It isn't the source of each session. So every session from a user who first arrived through organic search counts as "Organic Search", even if they came back later through an email or an ad. That means:
- channels that bring in new users get credit for later repeat purchases
- channels that drive return visits (email, retargeting) are under-credited

Session-scoped attribution would need the `source`/`medium`/`campaign` event parameters on `session_start`/`page_view` events, which are only partly filled in this sample. That's a natural next iteration.

## Dataset limits
- **Obfuscated:** Google replaced some values with `<Other>` or `(data deleted)`, and the sample's revenue is altered too. Use the numbers for relative comparisons between channels, not as real store figures.
- **Holiday window:** Nov 2020 – Jan 2021 includes Black Friday, Cyber Monday and the December peak, then a January drop-off. Treat conversion trends as seasonal.
- **No cost data:** there's no ad spend, so no ROAS or CPA. "Scale" recommendations rest on conversion and revenue per user, not on return on spend.
