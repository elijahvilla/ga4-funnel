# Looker Studio dashboard: build steps

One page, about 20 minutes. Data sources are the BigQuery tables in `market-chanel-project.ga4_funnel`.

## 1. Connect the data
lookerstudio.google.com → **Create → Report** → **BigQuery** → My Projects → `market-chanel-project` → `ga4_funnel`. Add these four tables as data sources (use **Add data** for each one after the first):
- `channel_group_kpis`
- `funnel`
- `funnel_by_channel`
- `channel_weekly`

## 2. Layout (top to bottom)
**Title:** "Google Merchandise Store: Funnel & Channel Performance (Nov 2020 – Jan 2021)"

**Row 1: scorecards** (data source `channel_group_kpis`; set each to Sum, except Conversion Rate)
- Sessions = SUM(sessions) → 360,129
- Revenue = SUM(revenue_usd) → $362,165
- Purchasing sessions = SUM(purchasing_sessions) → 4,848
- Conversion Rate: add a calculated field `SUM(purchasing_sessions) / SUM(sessions)` and format it as a percent → 1.35%

**Row 2, left: funnel** (data source `funnel`). Use a **Funnel chart** if your Looker Studio offers one, otherwise a **Bar chart**. Dimension `step_name`, metric `closed_sessions`, sorted by `step` ascending.

**Row 2, right: channel table** (data source `channel_group_kpis`). Table with dimension `channel_group`; metrics users, sessions, conversion_rate (percent), revenue_usd, revenue_per_user, aov_usd. Turn on heatmap for conversion_rate and revenue_per_user. Sort by revenue_usd descending.

**Row 3, left: weekly trend** (data source `channel_weekly`). Time series with dimension `session_week`, breakdown `channel_group`, metric revenue_usd. Add a second chart beside it with conversion_rate, or a toggle.

**Row 3, right: where each channel leaks** (data source `funnel_by_channel`). Bar chart with dimension `channel_group`; metrics view_to_cart, cart_to_checkout, checkout_to_purchase (percent).

**Footer text box:** "Source: bigquery-public-data.ga4_obfuscated_sample_ecommerce (obfuscated sample; attribution = traffic_source). SQL & memo: github.com/elijahvilla/ga4-funnel"

## 3. Share and capture
- **Share → Manage access → Anyone with the link can view.** Copy the link.
- File → Download → PDF, or take a screenshot. Save it as `dashboard/dashboard.png`.
- Paste the link into the README's Dashboard section.

Note: BigQuery sandbox tables expire after 60 days, and the dashboard will break when they do. Before that, either re-run `scripts/run.sh`, or switch the data sources to Google Sheets: export each `results/*.csv` into a Sheet and point the charts at the Sheet instead.
