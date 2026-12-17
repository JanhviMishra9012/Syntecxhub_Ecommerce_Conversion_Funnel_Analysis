-- E-commerce Conversion Funnel Analysis | SQLite-compatible SQL
-- Load data/clean_event_data.csv into a table named raw_events.
-- The source contains event-level rows. Session-level funnel counts use distinct Session_ID.

-- 1. Inspect event counts
SELECT Event, COUNT(*) AS Event_Rows, COUNT(DISTINCT Session_ID) AS Sessions
FROM raw_events GROUP BY Event ORDER BY CASE Event
 WHEN 'Browse' THEN 1 WHEN 'Add to Cart' THEN 2 WHEN 'Checkout' THEN 3 WHEN 'Purchase' THEN 4 ELSE 5 END;

-- 2. Funnel stage reach (distinct sessions)
SELECT
 COUNT(DISTINCT CASE WHEN Event='Browse' THEN Session_ID END) AS Browse_Sessions,
 COUNT(DISTINCT CASE WHEN Event='Add to Cart' THEN Session_ID END) AS Add_to_Cart_Sessions,
 COUNT(DISTINCT CASE WHEN Event='Checkout' THEN Session_ID END) AS Checkout_Sessions,
 COUNT(DISTINCT CASE WHEN Event='Purchase' THEN Session_ID END) AS Purchase_Sessions
FROM raw_events;

-- 3. Session-level funnel and drop-offs. Uses conditional aggregation.
WITH session_flags AS (
 SELECT Session_ID,
  MAX(CASE WHEN Event='Browse' THEN 1 ELSE 0 END) AS browse_reached,
  MAX(CASE WHEN Event='Add to Cart' THEN 1 ELSE 0 END) AS cart_reached,
  MAX(CASE WHEN Event='Checkout' THEN 1 ELSE 0 END) AS checkout_reached,
  MAX(CASE WHEN Event='Purchase' THEN 1 ELSE 0 END) AS purchase_completed
 FROM raw_events GROUP BY Session_ID
)
SELECT
 SUM(browse_reached) AS browse_sessions,
 SUM(cart_reached) AS add_to_cart_sessions,
 SUM(checkout_reached) AS checkout_sessions,
 SUM(purchase_completed) AS purchase_sessions,
 ROUND(100.0*SUM(cart_reached)/NULLIF(SUM(browse_reached),0),2) AS browse_to_cart_pct,
 ROUND(100.0*SUM(checkout_reached)/NULLIF(SUM(cart_reached),0),2) AS cart_to_checkout_pct,
 ROUND(100.0*SUM(purchase_completed)/NULLIF(SUM(checkout_reached),0),2) AS checkout_to_purchase_pct,
 ROUND(100.0*SUM(purchase_completed)/NULLIF(SUM(browse_reached),0),2) AS overall_conversion_pct
FROM session_flags;

-- 4. Drop-off counts and rates by transition
WITH stage_counts AS (
 SELECT
  COUNT(DISTINCT CASE WHEN Event='Browse' THEN Session_ID END) AS browse_n,
  COUNT(DISTINCT CASE WHEN Event='Add to Cart' THEN Session_ID END) AS cart_n,
  COUNT(DISTINCT CASE WHEN Event='Checkout' THEN Session_ID END) AS checkout_n,
  COUNT(DISTINCT CASE WHEN Event='Purchase' THEN Session_ID END) AS purchase_n
 FROM raw_events
)
SELECT 'Browse → Add to Cart' AS transition, browse_n-cart_n AS dropoff_sessions,
 ROUND(100.0*(browse_n-cart_n)/NULLIF(browse_n,0),2) AS dropoff_pct FROM stage_counts
UNION ALL
SELECT 'Add to Cart → Checkout', cart_n-checkout_n,
 ROUND(100.0*(cart_n-checkout_n)/NULLIF(cart_n,0),2) FROM stage_counts
UNION ALL
SELECT 'Checkout → Purchase', checkout_n-purchase_n,
 ROUND(100.0*(checkout_n-purchase_n)/NULLIF(checkout_n,0),2) FROM stage_counts;

-- 5. Revenue metrics. Currency is unspecified in the source.
SELECT COUNT(*) AS purchase_rows, ROUND(SUM(Revenue),2) AS total_revenue,
 ROUND(AVG(Revenue),2) AS average_purchase_revenue,
 ROUND(MIN(Revenue),2) AS min_purchase_revenue,
 ROUND(MAX(Revenue),2) AS max_purchase_revenue
FROM raw_events WHERE Event='Purchase';

-- 6. Purchase-event channel mix ONLY. Not a channel conversion/attribution analysis.
SELECT Channel AS Purchase_Event_Channel, COUNT(DISTINCT Session_ID) AS Purchases,
 ROUND(SUM(Revenue),2) AS Revenue, ROUND(AVG(Revenue),2) AS Avg_Purchase_Revenue
FROM raw_events WHERE Event='Purchase'
GROUP BY Channel ORDER BY Purchases DESC;

-- 7. Purchase-event device mix ONLY. Not a session-level device conversion analysis.
SELECT Device AS Purchase_Event_Device, COUNT(DISTINCT Session_ID) AS Purchases,
 ROUND(SUM(Revenue),2) AS Revenue, ROUND(AVG(Revenue),2) AS Avg_Purchase_Revenue
FROM raw_events WHERE Event='Purchase'
GROUP BY Device ORDER BY Purchases DESC;

-- 8. Identify sessions whose device/channel/region/category changes across events.
SELECT
 COUNT(*) AS total_sessions,
 SUM(CASE WHEN device_n>1 THEN 1 ELSE 0 END) AS sessions_multiple_devices,
 SUM(CASE WHEN region_n>1 THEN 1 ELSE 0 END) AS sessions_multiple_regions,
 SUM(CASE WHEN channel_n>1 THEN 1 ELSE 0 END) AS sessions_multiple_channels,
 SUM(CASE WHEN category_n>1 THEN 1 ELSE 0 END) AS sessions_multiple_categories
FROM (
 SELECT Session_ID, COUNT(DISTINCT Device) device_n, COUNT(DISTINCT Region) region_n,
 COUNT(DISTINCT Channel) channel_n, COUNT(DISTINCT Product_Category) category_n
 FROM raw_events GROUP BY Session_ID
) q;

-- 9. Validate event sequence (expected ordered funnel)
WITH seq AS (
 SELECT Session_ID,
  GROUP_CONCAT(Event, ' > ') AS event_sequence
 FROM (SELECT Session_ID, Event FROM raw_events ORDER BY Session_ID,
  CASE Event WHEN 'Browse' THEN 1 WHEN 'Add to Cart' THEN 2 WHEN 'Checkout' THEN 3 WHEN 'Purchase' THEN 4 ELSE 5 END)
 GROUP BY Session_ID
)
SELECT event_sequence, COUNT(*) AS sessions FROM seq GROUP BY event_sequence ORDER BY sessions DESC;
