-- 04_channel_kpis.sql
-- Channel scorecard by source / medium / campaign:
-- users, sessions, conversion rate, revenue, revenue per user, and AOV.
--   conversion_rate  = sessions with a purchase / sessions
--   revenue_per_user = revenue / distinct users
--   aov              = revenue / purchase events

CREATE OR REPLACE TABLE ga4_funnel.channel_kpis AS
SELECT
  channel_group,
  source,
  medium,
  campaign,
  COUNT(DISTINCT user_pseudo_id)                                      AS users,
  COUNT(*)                                                            AS sessions,
  COUNTIF(has_purchase)                                               AS purchasing_sessions,
  SUM(purchases)                                                      AS purchases,
  ROUND(SUM(revenue_usd), 2)                                          AS revenue_usd,
  ROUND(SAFE_DIVIDE(COUNTIF(has_purchase), COUNT(*)), 4)              AS conversion_rate,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), COUNT(DISTINCT user_pseudo_id)), 2) AS revenue_per_user,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), SUM(purchases)), 2)             AS aov_usd
FROM ga4_funnel.sessions
GROUP BY channel_group, source, medium, campaign
ORDER BY sessions DESC;
