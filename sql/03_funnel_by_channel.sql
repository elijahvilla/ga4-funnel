-- 03_funnel_by_channel.sql
-- Closed funnel broken out by channel group: where does each channel drop off?

CREATE OR REPLACE TABLE ga4_funnel.funnel_by_channel AS
SELECT
  channel_group,
  COUNT(*)                   AS sessions,
  COUNTIF(f1_view_item)      AS view_item,
  COUNTIF(f2_add_to_cart)    AS add_to_cart,
  COUNTIF(f3_begin_checkout) AS begin_checkout,
  COUNTIF(f4_purchase)       AS purchase,
  ROUND(SAFE_DIVIDE(COUNTIF(f1_view_item),      COUNT(*)), 4)                  AS view_rate,
  ROUND(SAFE_DIVIDE(COUNTIF(f2_add_to_cart),    COUNTIF(f1_view_item)), 4)      AS view_to_cart,
  ROUND(SAFE_DIVIDE(COUNTIF(f3_begin_checkout), COUNTIF(f2_add_to_cart)), 4)    AS cart_to_checkout,
  ROUND(SAFE_DIVIDE(COUNTIF(f4_purchase),       COUNTIF(f3_begin_checkout)), 4) AS checkout_to_purchase,
  ROUND(SAFE_DIVIDE(COUNTIF(f4_purchase),       COUNT(*)), 4)                  AS session_to_purchase
FROM ga4_funnel.sessions
GROUP BY channel_group
ORDER BY sessions DESC;
