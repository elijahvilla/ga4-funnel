# E-commerce Marketing Funnel & Channel Analysis

Which marketing channels actually turn visitors into buyers? This project uses BigQuery SQL on Google's public **GA4 e-commerce sample** (the Google Merchandise Store, Nov 2020 – Jan 2021) to build a session-to-purchase funnel and compare conversion rate and revenue per user by source, medium and campaign. Results go into a **Looker Studio** dashboard and a one-page recommendation memo ([MEMO.md](MEMO.md)).

**Stack:** SQL (BigQuery), Google Analytics 4 export schema, Looker Studio

## Data
`bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`: Google's GA4 BigQuery export for its own merch store. It's obfuscated, so some values show up as `<Other>` / `(data deleted)`. Free to query in the BigQuery sandbox.

## Pipeline
```
raw GA4 events (one row per event)
  └─ 01_build_sessions.sql   → ga4_funnel.sessions          one row per session: funnel flags, revenue, channel
       ├─ 02_funnel.sql            → ga4_funnel.funnel             overall closed + open funnel
       ├─ 03_funnel_by_channel.sql → ga4_funnel.funnel_by_channel  where each channel drops off
       ├─ 04_channel_kpis.sql      → ga4_funnel.channel_kpis       users, sessions, CVR, revenue/user, AOV by source/medium/campaign
       ├─ 05_channel_weekly.sql    → ga4_funnel.channel_weekly     weekly trend by channel
       └─ 06_channel_group_kpis.sql → ga4_funnel.channel_group_kpis channel scorecard (distinct users)
```
`00_profile.sql` and `00_event_names.sql` profile the raw data first. See [docs/data_dictionary.md](docs/data_dictionary.md) for every column and [docs/methodology.md](docs/methodology.md) for the sessionizing, funnel and attribution choices.

## How to run
1. Turn on the [BigQuery sandbox](https://cloud.google.com/bigquery/docs/sandbox) and create a project (no billing needed).
2. Install the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install), then run `gcloud auth login`.
3. `GCP_PROJECT=<your-project-id> bash scripts/run.sh`

The script builds the tables in your project and writes CSVs to `results/`. Sandbox tables expire after 60 days, so re-run the script to rebuild them.

## Results
Data: **4,295,584 events** · 92 days · **360,129 sessions** · **270,154 users** · 5,692 purchases · $362,165 revenue (obfuscated)

**Funnel (closed, same session):** 360,129 sessions → 77,020 view an item (21.4%) → 15,173 add to cart (4.2%) → 5,959 begin checkout (1.65%) → 2,848 purchase (0.79%). The biggest leak is product page → cart: 80.3% of sessions that view an item drop there. 4,848 sessions contain a purchase, but only 2,848 complete the full path in one session, so many buyers build a cart and come back later.

| Channel | Users | Conv. rate | Revenue share | Rev / user |
|---|---:|---:|---:|---:|
| Organic Search | 112,358 | 1.10% | 28.7% | $0.93 |
| Obfuscated / Unknown | 65,309 | 1.62% | 23.7% | $1.32 |
| Referral | 55,495 | 1.66% | 23.1% | $1.51 |
| Direct | 75,951 | 1.29% | 22.0% | $1.05 |
| Paid Search | 15,528 | 0.98% | 2.5% | $0.58 |

Key findings (full write-up in [MEMO.md](MEMO.md)):
- Paid search is last on conversion, revenue per user and AOV ($54.55).
- The store's own domain is credited as a referral source with 12.8% of revenue, which points to a missing referral exclusion.
- Weeks of Nov 16 – Dec 14 drove 65.2% of revenue. Conversion fell from 1.99% (week of Dec 7) to 0.56% (week of Jan 4).

All outputs are in [`results/`](results/).

## Dashboard
Built in Looker Studio (now Data Studio) on the BigQuery output tables (`channel_group_kpis`, `funnel`, `channel_weekly`).

**Live report:** https://datastudio.google.com/reporting/3b507a25-e665-4b53-935d-a5309484061c (opens for anyone with a Google account; the screenshot below shows the same page)

![Dashboard](dashboard/dashboard.png)

It has KPI scorecards, a channel table (users, sessions, conversion rate, revenue, revenue per user, AOV), conversion rate by channel, the closed session-to-purchase funnel, and weekly revenue by channel showing the Nov–Dec holiday peak.
