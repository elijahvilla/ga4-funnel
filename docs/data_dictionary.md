# Data dictionary

All tables live in the `ga4_funnel` dataset of your own Google Cloud project. They're built by `scripts/run.sh` from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` (Nov 1, 2020 – Jan 31, 2021).

## `ga4_funnel.sessions` (one row per session)
| column | type | meaning |
|---|---|---|
| session_key | STRING | `user_pseudo_id-ga_session_id`; unique per session |
| user_pseudo_id | STRING | GA4's pseudonymous browser/device id |
| ga_session_id | INT64 | session id from `event_params` (key `ga_session_id`) |
| session_date | DATE | date of the session's first event |
| session_week | DATE | Monday of the session's week |
| source / medium / campaign | STRING | `traffic_source.*`: the user's **first-touch** acquisition source |
| source_medium | STRING | `source / medium` label |
| channel_group | STRING | simplified GA4 default channel group (Direct, Organic Search, Paid Search, Referral, Obfuscated / Unknown, Other) |
| device_category, country | STRING | from the session's events |
| events | INT64 | events in the session |
| has_view_item, has_add_to_cart, has_begin_checkout, has_purchase | BOOL | the session fired that event at least once (open funnel) |
| f1_view_item … f4_purchase | BOOL | closed funnel: the step **and every earlier step** happened |
| purchases | INT64 | `purchase` events in the session |
| revenue_usd | FLOAT64 | sum of `ecommerce.purchase_revenue_in_usd` on purchase events |

Events with no `ga_session_id` are excluded; `results/00_profile.csv` reports how many.

## `ga4_funnel.funnel`
One row per step (session → view_item → add_to_cart → begin_checkout → purchase): `closed_sessions`, `pct_of_sessions`, `step_conversion` (vs. the previous step) and `open_sessions`.

## `ga4_funnel.funnel_by_channel`
The closed funnel counts per `channel_group`, plus step rates: `view_rate`, `view_to_cart`, `cart_to_checkout`, `checkout_to_purchase`, `session_to_purchase`.

## `ga4_funnel.channel_kpis`
Per channel_group × source × medium × campaign:
| column | definition |
|---|---|
| users | distinct `user_pseudo_id` |
| sessions | sessions |
| purchasing_sessions | sessions with ≥1 purchase |
| purchases | purchase events |
| revenue_usd | total purchase revenue |
| conversion_rate | purchasing_sessions / sessions |
| revenue_per_user | revenue_usd / users |
| aov_usd | revenue_usd / purchases |

Users can appear in more than one row (see methodology), so don't add `users` up across rows.

## `ga4_funnel.channel_group_kpis`
The same KPIs per `channel_group`, with true distinct users, plus `revenue_share` (the group's share of total revenue). Use this table for channel-level scorecards.

## `ga4_funnel.channel_weekly`
The same KPIs per `session_week` × `channel_group`, used for trend lines.
