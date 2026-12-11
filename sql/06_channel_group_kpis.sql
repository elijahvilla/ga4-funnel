-- 06_channel_group_kpis.sql
-- Channel-group scorecard. Computed from sessions, NOT by summing channel_kpis rows:
-- in this obfuscated sample a user's traffic_source isn't always constant across
-- sessions, so 270,154 distinct users show up 333,544 times across source/medium/campaign
-- rows. Summing those rows would overstate users and understate revenue per user.

CREATE OR REPLACE TABLE ga4_funnel.channel_group_kpis AS
WITH t AS (SELECT SUM(revenue_usd) AS total_revenue FROM ga4_funnel.sessions)
SELECT
  channel_group,
  COUNT(DISTINCT user_pseudo_id)                                      AS users,
  COUNT(*)                                                            AS sessions,
  COUNTIF(has_purchase)                                               AS purchasing_sessions,
  SUM(purchases)                                                      AS purchases,
  ROUND(SUM(revenue_usd), 2)                                          AS revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), ANY_VALUE(t.total_revenue)), 4) AS revenue_share,
  ROUND(SAFE_DIVIDE(COUNTIF(has_purchase), COUNT(*)), 4)              AS conversion_rate,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), COUNT(DISTINCT user_pseudo_id)), 2) AS revenue_per_user,
  ROUND(SAFE_DIVIDE(SUM(revenue_usd), SUM(purchases)), 2)             AS aov_usd
FROM ga4_funnel.sessions, t
GROUP BY channel_group
ORDER BY revenue_usd DESC;
