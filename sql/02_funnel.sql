-- 02_funnel.sql
-- Session-to-purchase funnel, overall. Two views:
--   closed = a session counts at a step only if it hit every earlier step
--   open   = a session counts at a step if it ever hit it
-- The gap between them shows sessions that skip steps (e.g. buy without a tracked view_item).

CREATE OR REPLACE TABLE ga4_funnel.funnel AS
WITH totals AS (
  SELECT
    COUNT(*)                   AS sessions,
    COUNTIF(f1_view_item)      AS c_view_item,
    COUNTIF(f2_add_to_cart)    AS c_add_to_cart,
    COUNTIF(f3_begin_checkout) AS c_begin_checkout,
    COUNTIF(f4_purchase)       AS c_purchase,
    COUNTIF(has_view_item)      AS o_view_item,
    COUNTIF(has_add_to_cart)    AS o_add_to_cart,
    COUNTIF(has_begin_checkout) AS o_begin_checkout,
    COUNTIF(has_purchase)       AS o_purchase
  FROM ga4_funnel.sessions
),
steps AS (
  SELECT 1 AS step, 'session'        AS step_name, sessions         AS closed_sessions, sessions         AS open_sessions, sessions AS base FROM totals UNION ALL
  SELECT 2, 'view_item',      c_view_item,      o_view_item,      sessions FROM totals UNION ALL
  SELECT 3, 'add_to_cart',    c_add_to_cart,    o_add_to_cart,    sessions FROM totals UNION ALL
  SELECT 4, 'begin_checkout', c_begin_checkout, o_begin_checkout, sessions FROM totals UNION ALL
  SELECT 5, 'purchase',       c_purchase,       o_purchase,       sessions FROM totals
)
SELECT
  step,
  step_name,
  closed_sessions,
  ROUND(SAFE_DIVIDE(closed_sessions, base), 4) AS pct_of_sessions,
  ROUND(SAFE_DIVIDE(closed_sessions,
        LAG(closed_sessions) OVER (ORDER BY step)), 4) AS step_conversion,
  open_sessions
FROM steps;
