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
       └─ 05_channel_weekly.sql    → ga4_funnel.channel_weekly     weekly trend by channel
```
`00_profile.sql` and `00_event_names.sql` profile the raw data first. See [docs/data_dictionary.md](docs/data_dictionary.md) for every column and [docs/methodology.md](docs/methodology.md) for the sessionizing, funnel and attribution choices.

## How to run
1. Turn on the [BigQuery sandbox](https://cloud.google.com/bigquery/docs/sandbox) and create a project (no billing needed).
2. Install the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install), then run `gcloud auth login`.
3. `GCP_PROJECT=<your-project-id> bash scripts/run.sh`

The script builds the tables in your project and writes CSVs to `results/`. Sandbox tables expire after 60 days, so re-run the script to rebuild them.

## Results
_Pending first run._

## Dashboard
_Pending: Looker Studio link and screenshots go in `dashboard/`._
