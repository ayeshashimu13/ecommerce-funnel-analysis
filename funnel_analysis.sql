-- ============================================================
-- E-Commerce Conversion Funnel & User Behavior Analysis
-- Dataset: eCommerce Behavior Data (Kaggle)
-- Platform: Google BigQuery
-- Author: Ayesha Akter Shimo
-- Date: May 2026
-- ============================================================


-- ============================================================
-- QUERY 1: Overall Funnel — View → Cart → Purchase
-- Goal: Understand the big picture. How many users move
--        through each step of the buying journey?
-- ============================================================

SELECT
  COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END) AS view_sessions,
  COUNT(DISTINCT CASE WHEN event_type = 'cart' THEN user_session END) AS cart_sessions,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) AS purchase_sessions,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = 'cart' THEN user_session END) * 100.0 /
        COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END), 2) AS view_to_cart_pct,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) * 100.0 /
        COUNT(DISTINCT CASE WHEN event_type = 'cart' THEN user_session END), 2) AS cart_to_purchase_pct
FROM `funnel-analysis-495909.ecommerce.events`;

-- RESULTS:
-- view_sessions: 117,406 | cart_sessions: 5,077 | purchase_sessions: 8,256
-- view_to_cart: 4.32% | cart_to_purchase: 162.62%
--
-- INSIGHT: Only 4.32% of browsing sessions lead to an add-to-cart action,
-- indicating a major drop-off at the consideration stage. Purchase sessions
-- exceed cart sessions, suggesting a direct "Buy Now" path exists that
-- bypasses the traditional cart flow.


-- ============================================================
-- QUERY 2: Top 10 Categories by Conversion Rate
-- Goal: Which product categories convert the best?
-- ============================================================

SELECT
  category_code,
  COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END) AS views,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) AS purchases,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) * 100.0 /
        COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END), 2) AS conversion_pct
FROM `funnel-analysis-495909.ecommerce.events`
WHERE category_code IS NOT NULL
GROUP BY category_code
HAVING views >= 100
ORDER BY conversion_pct DESC
LIMIT 10;

-- RESULTS:
-- 1. electronics.smartphone    | 39,204 views | 3,891 purchases | 9.93%
-- 2. appliances.kitchen.toster |    114 views |    11 purchases | 9.65%
-- 3. fmcg.diapers             |    178 views |    16 purchases | 8.99%
-- 4. appliances.kitchen.microwave | 541 views |    47 purchases | 8.69%
-- 5. appliances.iron           |    505 views |    41 purchases | 8.12%
-- 6. appliances.kitchen.kettle |    672 views |    54 purchases | 8.04%
-- 7. electronics.audio.headphone | 4,737 views | 381 purchases | 8.04%
-- 8. electronics.video.tv      |  2,784 views |   221 purchases | 7.94%
-- 9. appliances.environment.water | 596 views |    47 purchases | 7.89%
--
-- INSIGHT: Smartphones lead with the highest conversion rate (9.93%) and
-- massive volume. Electronics categories dominate the top performers.
-- The business should prioritize smartphone promotions and optimize
-- the electronics browsing experience.


-- ============================================================
-- QUERY 3: Bottom 10 Categories by Conversion Rate
-- Goal: Which categories are losing customers?
-- ============================================================

SELECT
  category_code,
  COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END) AS views,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) AS purchases,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) * 100.0 /
        COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END), 2) AS conversion_pct
FROM `funnel-analysis-495909.ecommerce.events`
WHERE category_code IS NOT NULL
GROUP BY category_code
HAVING views >= 100
ORDER BY conversion_pct ASC
LIMIT 10;

-- RESULTS:
-- 1. apparel.costume           | 144 views | 0 purchases | 0.00%
-- 2. accessories.winch         | 113 views | 0 purchases | 0.00%
-- 3. apparel.underwear         | 142 views | 1 purchase  | 0.70%
-- 4. furniture.bedroom.pillow  | 277 views | 2 purchases | 0.72%
-- 5. apparel.tshirt            | 131 views | 1 purchase  | 0.76%
-- 6. computers.components.motherboard | 176 views | 2 purchases | 1.14%
-- 7. electronics.camera.video  | 169 views | 2 purchases | 1.18%
-- 8. furniture.living_room.sofa | 605 views | 8 purchases | 1.32%
-- 9. auto.accessories.radar    | 147 views | 2 purchases | 1.36%
-- 10. sport.bicycle            | 575 views | 8 purchases | 1.39%
--
-- INSIGHT: Apparel categories (costumes, underwear, t-shirts) have near-zero
-- conversion rates. Furniture also struggles. Users browse these categories
-- but rarely purchase, possibly preferring to buy clothing and furniture
-- in physical stores. The business should evaluate whether investment in
-- these categories is justified.


-- ============================================================
-- QUERY 4: Hourly Activity & Conversion Patterns
-- Goal: When do users shop and when do they buy?
-- ============================================================

SELECT
  EXTRACT(HOUR FROM event_time) AS hour_of_day,
  COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END) AS view_sessions,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) AS purchase_sessions,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) * 100.0 /
        COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_session END), 2) AS conversion_pct
FROM `funnel-analysis-495909.ecommerce.events`
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- RESULTS (selected hours):
-- Hour 1:  103 views    |    0 purchases | 0.00%
-- Hour 2:  6,097 views  |  282 purchases | 4.63%
-- Hour 3:  12,269 views |  733 purchases | 5.97%
-- Hour 5:  15,784 views | 1,100 purchases | 6.97%
-- Hour 6:  16,349 views | 1,196 purchases | 7.32% (peak conversion)
-- Hour 8:  18,537 views | 1,250 purchases | 6.74% (peak traffic)
-- Hour 10: 6,917 views  |  464 purchases | 6.71%
--
-- INSIGHT: Peak traffic occurs during hours 7-9 UTC, while the highest
-- conversion rate (7.32%) is at hour 6 UTC. Activity drops sharply
-- after hour 10. Promotional campaigns and flash sales should be
-- scheduled during peak conversion hours (5-9 UTC) to maximize ROI.


-- ============================================================
-- QUERY 5: Top 10 Brands by Revenue
-- Goal: Which brands bring in the most money?
-- ============================================================

SELECT
  brand,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_session END) AS purchase_sessions,
  ROUND(SUM(CASE WHEN event_type = 'purchase' THEN price ELSE 0 END), 2) AS total_revenue,
  ROUND(AVG(CASE WHEN event_type = 'purchase' THEN price END), 2) AS avg_price
FROM `funnel-analysis-495909.ecommerce.events`
WHERE brand IS NOT NULL
GROUP BY brand
ORDER BY total_revenue DESC
LIMIT 10;

-- RESULTS:
-- 1. Apple   | 1,669 purchases | $1,519,044.45 | avg ~$910
-- 2. Samsung | 2,039 purchases |   $672,458.18 | avg ~$330
-- 3. Xiaomi  |   677 purchases |   $113,062.51
-- 4. Huawei  |   309 purchases |    $74,112.86
-- 5. Acer    |    80 purchases |    $49,605.81
-- 6. Lucente |   153 purchases |    $48,935.02
-- 7. LG      |    95 purchases |    $46,097.70
-- 8. Lenovo  |    70 purchases |    $24,291.64
-- 9. Oppo    |   102 purchases |    $22,181.29
-- 10. HP     |    58 purchases |    $20,937.89
--
-- INSIGHT: Apple generates 2x more revenue than Samsung despite having
-- fewer transactions, driven by a significantly higher average price.
-- The top 2 brands account for over $2.1M in revenue. The business
-- should ensure Apple and Samsung products have premium placement
-- and optimized product pages.


-- ============================================================
-- QUERY 6: Event Type Summary
-- Goal: Basic count of all event types in the dataset
-- ============================================================

SELECT event_type, COUNT(*) AS total_events
FROM `funnel-analysis-495909.ecommerce.events`
GROUP BY event_type
ORDER BY total_events DESC;

-- RESULTS:
-- view:     481,833
-- purchase:   9,758
-- cart:       8,409
--
-- INSIGHT: Views dominate the dataset (96.4%), with purchases and cart
-- additions each making up less than 2% of all events.


-- ============================================================
-- END OF ANALYSIS
-- ============================================================
