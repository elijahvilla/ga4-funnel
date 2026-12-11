-- 01_build_sessions.sql
-- Sessionize the raw event stream: one row per session with funnel-step flags,
-- revenue, and the user's acquisition channel. Every later table reads from this.
--
-- Session key = user_pseudo_id + ga_session_id (GA4 has no single session id column).
-- Attribution = traffic_source.*, which in the GA4 export is the user's FIRST-touch
-- source/medium/campaign, not the session's. See docs/methodology.md.

CREATE SCHEMA IF NOT EXISTS ga4_funnel OPTIONS (location = 'US');

CREATE OR REPLACE TABLE ga4_funnel.sessions AS
WITH ev AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS ga_session_id,
    PARSE_DATE('%Y%m%d', event_date)      AS event_date,
    event_name,
    traffic_source.source                  AS source,
    traffic_source.medium                  AS medium,
    traffic_source.name                    AS campaign,
    device.category                        AS device_category,
    geo.country                            AS country,
    ecommerce.purchase_revenue_in_usd      AS purchase_revenue_usd
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sessions AS (
  SELECT
    CONCAT(user_pseudo_id, '-', CAST(ga_session_id AS STRING)) AS session_key,
    user_pseudo_id,
    ga_session_id,
    MIN(event_date)                                    AS session_date,
    ANY_VALUE(source)                                  AS source,
    ANY_VALUE(medium)                                  AS medium,
    ANY_VALUE(campaign)                                AS campaign,
    ANY_VALUE(device_category)                         AS device_category,
    ANY_VALUE(country)                                 AS country,
    COUNT(*)                                           AS events,
    LOGICAL_OR(event_name = 'view_item')               AS has_view_item,
    LOGICAL_OR(event_name = 'add_to_cart')             AS has_add_to_cart,
    LOGICAL_OR(event_name = 'begin_checkout')          AS has_begin_checkout,
    LOGICAL_OR(event_name = 'purchase')                AS has_purchase,
    COUNTIF(event_name = 'purchase')                   AS purchases,
    SUM(IF(event_name = 'purchase', IFNULL(purchase_revenue_usd, 0), 0)) AS revenue_usd
  FROM ev
  WHERE ga_session_id IS NOT NULL
  GROUP BY user_pseudo_id, ga_session_id
)
SELECT
  *,
  DATE_TRUNC(session_date, WEEK(MONDAY)) AS session_week,
  CONCAT(source, ' / ', medium)          AS source_medium,
  -- Simplified GA4 default channel grouping for the values present in this sample.
  CASE
    WHEN source = '(direct)' AND medium IN ('(none)', '(not set)') THEN 'Direct'
    WHEN medium = 'organic'                                        THEN 'Organic Search'
    WHEN medium IN ('cpc', 'ppc', 'paid', 'paidsearch')            THEN 'Paid Search'
    WHEN medium = 'referral'                                       THEN 'Referral'
    WHEN medium IN ('<Other>', '(data deleted)')
      OR source IN ('<Other>', '(data deleted)')                   THEN 'Obfuscated / Unknown'
    ELSE 'Other'
  END AS channel_group,
  -- Closed funnel: a session only counts at a step if it also hit every earlier step.
  has_view_item                                                         AS f1_view_item,
  has_view_item AND has_add_to_cart                                     AS f2_add_to_cart,
  has_view_item AND has_add_to_cart AND has_begin_checkout              AS f3_begin_checkout,
  has_view_item AND has_add_to_cart AND has_begin_checkout AND has_purchase AS f4_purchase
FROM sessions;
