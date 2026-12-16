# Methodology and limits

## Sessionizing

GA4's BigQuery export has one row per event and no session table. A session is identified by `user_pseudo_id` plus the `ga_session_id` event parameter. Events without `ga_session_id` are dropped and counted in the profile.

## Funnel

The steps are session, `view_item`, `add_to_cart`, `begin_checkout` and `purchase`.

The closed funnel is the main view. A session counts at a step only if it also hit every earlier step, which is how people normally read a funnel chart.

The open funnel counts a session at a step if it ever hit that step. Some sessions skip tracked steps, for example a purchase without a tracked `view_item`, so the open count can be higher than the closed count. The difference measures tracking quality.

## Attribution

Read this before you trust a channel number. In the GA4 export, `traffic_source.source/medium/name` is the user's first-touch acquisition source, not the source of each session. Every session from a user who first arrived through organic search counts as Organic Search, even when the user came back later through an email or an ad. Channels that bring in new users get credit for later repeat purchases, and channels that drive return visits, like email and retargeting, get too little credit.

In this sample, source, medium and campaign never vary within a session. 0 of 360,129 sessions have more than one value, so each session gets one channel. They do vary across sessions for 42,263 of 270,154 users (15.6%), which a true first-touch field shouldn't do. Google's obfuscation most likely causes this. Because of it, user counts are always `COUNT(DISTINCT user_pseudo_id)` at the level being reported, in `06_channel_group_kpis.sql`. Adding up rows of `channel_kpis` would count 333,544 users instead of 270,154.

Session-scoped attribution would need the `source`, `medium` and `campaign` event parameters on `session_start` and `page_view` events. This sample fills them only partly, so that is the next iteration.

## Dataset limits

Google replaced some values with `<Other>` or `(data deleted)` and altered the revenue. Use the numbers to compare channels, not as real store figures.

The window from November 2020 to January 2021 includes Black Friday, Cyber Monday, the December peak and the January drop. Treat conversion trends as seasonal.

The data has no ad spend, so there is no ROAS or CPA. The recommendations to scale a channel rest on conversion and revenue per user, not on return on spend.
