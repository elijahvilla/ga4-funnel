# Looker Studio dashboard: build steps

One page, about 20 minutes. The data sources are the BigQuery tables in `<your-gcp-project>.ga4_funnel`.

## 1. Connect the data

In lookerstudio.google.com, choose Create, then Report, then BigQuery. Open My Projects, then `<your-gcp-project>`, then `ga4_funnel`. Add these four tables as data sources, using Add data for each one after the first:

- `channel_group_kpis`
- `funnel`
- `funnel_by_channel`
- `channel_weekly`

## 2. Layout, top to bottom

Title: "Google Merchandise Store: Funnel and Channel Performance (Nov 2020 to Jan 2021)"

Row 1 is four scorecards from `channel_group_kpis`. Set each to Sum except Conversion Rate.

- Sessions is SUM(sessions), which shows 360,129.
- Revenue is SUM(revenue_usd), which shows $362,165.
- Purchasing sessions is SUM(purchasing_sessions), which shows 4,848.
- Conversion Rate is a calculated field, `SUM(purchasing_sessions) / SUM(sessions)`, formatted as a percent. It shows 1.35%.

Row 2, left, is the funnel from `funnel`. Use a funnel chart if your Looker Studio has one, otherwise a bar chart. Set the dimension to `step_name` and the metric to `closed_sessions`, sorted by `step` ascending.

Row 2, right, is the channel table from `channel_group_kpis`. Set the dimension to `channel_group` and the metrics to users, sessions, conversion_rate as a percent, revenue_usd, revenue_per_user and aov_usd. Turn on the heatmap for conversion_rate and revenue_per_user, and sort by revenue_usd descending.

Row 3, left, is the weekly trend from `channel_weekly`. Make a time series with dimension `session_week`, breakdown `channel_group` and metric revenue_usd. Add a second chart beside it for conversion_rate, or a toggle.

Row 3, right, shows where each channel leaks, from `funnel_by_channel`. Make a bar chart with dimension `channel_group` and the metrics view_to_cart, cart_to_checkout and checkout_to_purchase as percents.

Footer text box: "Source: bigquery-public-data.ga4_obfuscated_sample_ecommerce (obfuscated sample; attribution = traffic_source). SQL and memo: github.com/elijahvilla/ga4-funnel"

## 3. Share and capture

1. Choose Share, then Manage access, then Anyone with the link can view. Copy the link.
2. Choose File, then Download, then PDF, or take a screenshot. Save it as `dashboard/dashboard.png`.
3. Paste the link into the README's Dashboard section.

BigQuery sandbox tables expire after 60 days, and the dashboard breaks when they do. Before then, rerun `scripts/run.sh`, or move the data sources to Google Sheets: export each `results/*.csv` into a Sheet and point the charts at it.
