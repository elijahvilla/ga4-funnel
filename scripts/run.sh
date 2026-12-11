#!/usr/bin/env bash
# Run the whole pipeline in BigQuery and export the result tables to results/*.csv.
#
#   GCP_PROJECT=my-sandbox-project bash scripts/run.sh
#
# Needs the Google Cloud CLI (bq) and `gcloud auth login`. Works in the BigQuery
# sandbox (no billing): the whole run scans well under 1 GB of the 1 TB free tier.
set -euo pipefail

: "${GCP_PROJECT:?Set GCP_PROJECT to your Google Cloud project id}"
cd "$(dirname "$0")/.."

BQ=bq
command -v bq >/dev/null 2>&1 || BQ=bq.cmd   # Git Bash on Windows
q() { "$BQ" --project_id="$GCP_PROJECT" --quiet query --use_legacy_sql=false --max_rows=100000 "$@"; }

mkdir -p results

echo "== profiling raw events"
q --format=csv < sql/00_profile.sql      > results/00_profile.csv
q --format=csv < sql/00_event_names.sql  > results/00_event_names.csv

for f in sql/01_build_sessions.sql sql/02_funnel.sql sql/03_funnel_by_channel.sql \
         sql/04_channel_kpis.sql sql/05_channel_weekly.sql sql/06_channel_group_kpis.sql; do
  echo "== $f"
  q --format=none < "$f"
done

echo "== exporting tables"
q --format=csv "SELECT * FROM ga4_funnel.funnel ORDER BY step"                       > results/funnel.csv
q --format=csv "SELECT * FROM ga4_funnel.funnel_by_channel ORDER BY sessions DESC"   > results/funnel_by_channel.csv
q --format=csv "SELECT * FROM ga4_funnel.channel_kpis ORDER BY sessions DESC"        > results/channel_kpis.csv
q --format=csv "SELECT * FROM ga4_funnel.channel_group_kpis ORDER BY revenue_usd DESC" > results/channel_group_kpis.csv
q --format=csv "SELECT * FROM ga4_funnel.channel_weekly ORDER BY session_week, channel_group" > results/channel_weekly.csv
q --format=csv "SELECT COUNT(*) AS sessions, COUNT(DISTINCT user_pseudo_id) AS users,
                       ROUND(SUM(revenue_usd),2) AS revenue_usd, SUM(purchases) AS purchases
                FROM ga4_funnel.sessions"                                             > results/sessions_summary.csv

echo "done: results/*.csv"
