-- 05_channel_weekly.sql
-- Weekly trend by channel group (weeks start Monday). Feeds the dashboard's trend chart
-- and the memo's seasonality check (Black Friday / holiday peak vs. January).

CREATE OR REPLACE TABLE ga4_funnel.channel_weekly AS
SELECT
  session_week,
  channel_group,
  COUNT(DISTINCT user_pseudo_id)                             AS users,
  COUNT(*)                                                   AS sessions,
  COUNTIF(has_purchase)                                      AS purchasing_sessions,
  ROUND(SUM(revenue_usd), 2)                                 AS revenue_usd,
  ROUND(SAFE_DIVIDE(COUNTIF(has_purchase), COUNT(*)), 4)     AS conversion_rate,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), COUNT(DISTINCT user_pseudo_id)), 2) AS revenue_per_user
FROM ga4_funnel.sessions
GROUP BY session_week, channel_group
ORDER BY session_week, channel_group;
