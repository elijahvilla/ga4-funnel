-- 00_profile.sql
-- Profile the raw GA4 export before modeling it: size, date range, users,
-- sessions, and how many events can't be tied to a session.
-- Source: bigquery-public-data.ga4_obfuscated_sample_ecommerce (Google Merchandise Store)

WITH ev AS (
  SELECT
    event_date,
    event_name,
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS ga_session_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
  COUNT(*)                                                    AS total_events,
  MIN(PARSE_DATE('%Y%m%d', event_date))                       AS first_date,
  MAX(PARSE_DATE('%Y%m%d', event_date))                       AS last_date,
  COUNT(DISTINCT event_date)                                  AS days,
  COUNT(DISTINCT user_pseudo_id)                              AS users,
  COUNT(DISTINCT CONCAT(user_pseudo_id, '-', CAST(ga_session_id AS STRING))) AS sessions,
  COUNTIF(ga_session_id IS NULL)                              AS events_without_session_id,
  COUNT(DISTINCT event_name)                                  AS distinct_event_names,
  COUNTIF(event_name = 'purchase')                            AS purchase_events
FROM ev;
