# E-commerce marketing funnel and channel analysis

Which marketing channels turn visitors into buyers? This project runs BigQuery SQL on Google's public GA4 e-commerce sample, which covers the Google Merchandise Store from November 2020 to January 2021. It builds a session-to-purchase funnel and compares conversion rate and revenue per user by source, medium and campaign. The results feed a Looker Studio dashboard and a one-page recommendation memo, [MEMO.md](MEMO.md).

Stack: SQL (BigQuery), the Google Analytics 4 export schema, Looker Studio.

## Data

The source is `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, Google's GA4 BigQuery export for its own merch store. Google obfuscated it, so some values appear as `<Other>` or `(data deleted)`. It is free to query in the BigQuery sandbox.

## Pipeline

```
raw GA4 events (one row per event)
  └─ 01_build_sessions.sql      ga4_funnel.sessions            one row per session: funnel flags, revenue, channel
       ├─ 02_funnel.sql             ga4_funnel.funnel              overall closed and open funnel
       ├─ 03_funnel_by_channel.sql  ga4_funnel.funnel_by_channel   where each channel drops off
       ├─ 04_channel_kpis.sql       ga4_funnel.channel_kpis        users, sessions, CVR, revenue/user, AOV by source/medium/campaign
       ├─ 05_channel_weekly.sql     ga4_funnel.channel_weekly      weekly trend by channel
       └─ 06_channel_group_kpis.sql ga4_funnel.channel_group_kpis  channel scorecard (distinct users)
```

`00_profile.sql` and `00_event_names.sql` profile the raw data first. [docs/data_dictionary.md](docs/data_dictionary.md) describes every column, and [docs/methodology.md](docs/methodology.md) explains the sessionizing, funnel and attribution choices.

## How to run

1. Turn on the [BigQuery sandbox](https://cloud.google.com/bigquery/docs/sandbox) and create a project. No billing is needed.
2. Install the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) and run `gcloud auth login`.
3. Run `GCP_PROJECT=<your-project-id> bash scripts/run.sh`.

The script builds the tables in your project and writes CSVs to `results/`. Sandbox tables expire after 60 days, so rerun the script to rebuild them.

## Results

The data has 4,295,584 events over 92 days: 360,129 sessions, 270,154 users, 5,692 purchases and $362,165 in obfuscated revenue.

In the closed funnel, 360,129 sessions became 77,020 that viewed an item (21.4%), 15,173 that added to cart (4.2%), 5,959 that began checkout (1.65%) and 2,848 that purchased (0.79%). The biggest leak is between the product page and the cart: 80.3% of sessions that view an item stop there. 4,848 sessions contain a purchase, but only 2,848 complete the full path in one session, so many buyers build a cart and come back later.

| Channel | Users | Conv. rate | Revenue share | Rev / user |
|---|---:|---:|---:|---:|
| Organic Search | 112,358 | 1.10% | 28.7% | $0.93 |
| Obfuscated / Unknown | 65,309 | 1.62% | 23.7% | $1.32 |
| Referral | 55,495 | 1.66% | 23.1% | $1.51 |
| Direct | 75,951 | 1.29% | 22.0% | $1.05 |
| Paid Search | 15,528 | 0.98% | 2.5% | $0.58 |

Paid search is last on conversion, revenue per user and AOV ($54.55). The store's own domain is credited as a referral source with 12.8% of revenue, which points to a missing referral exclusion. The weeks of Nov 16 to Dec 14 drove 65.2% of revenue, and conversion fell from 1.99% the week of Dec 7 to 0.56% the week of Jan 4. [MEMO.md](MEMO.md) has the full write-up, and [`results/`](results/) has every output.

## Dashboard

The dashboard is built in Looker Studio on three BigQuery output tables: `channel_group_kpis`, `funnel` and `channel_weekly`. The [live report](https://datastudio.google.com/reporting/3b507a25-e665-4b53-935d-a5309484061c) opens for anyone with a Google account. The screenshot below shows the same page.

![Dashboard](dashboard/dashboard.png)

It has KPI scorecards, a channel table, conversion rate by channel, the closed funnel, and weekly revenue by channel with the November and December holiday peak.
