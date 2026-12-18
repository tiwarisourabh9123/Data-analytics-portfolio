-- 09  Payment methods, cancellations and buying patterns
-- Question : Which payment methods cancel the most, and when do customers buy?
-- Skills   : conditional aggregation, date functions (DAYNAME, HOUR)
USE retail_db;

SELECT  payment_method,
        COUNT(*)                                                         AS orders,
        ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                 AS share_pct,
        ROUND(100 * SUM(status = 'Cancelled') / COUNT(*), 1)             AS cancel_rate_pct,
        ROUND(100 * SUM(status = 'Returned')  / COUNT(*), 1)             AS return_rate_pct
FROM    orders
GROUP BY payment_method
ORDER BY orders DESC;

-- Orders by weekday
SELECT  DAYNAME(order_date)                 AS weekday,
        COUNT(*)                            AS orders
FROM    orders
GROUP BY DAYNAME(order_date), WEEKDAY(order_date)
ORDER BY WEEKDAY(order_date);

-- Orders by time of day
SELECT  CASE WHEN HOUR(order_date) BETWEEN 6  AND 11 THEN '1. Morning (6-11)'
             WHEN HOUR(order_date) BETWEEN 12 AND 17 THEN '2. Afternoon (12-17)'
             WHEN HOUR(order_date) BETWEEN 18 AND 22 THEN '3. Evening (18-22)'
             ELSE '4. Night (23-5)' END      AS time_of_day,
        COUNT(*)                             AS orders
FROM    orders
GROUP BY time_of_day
ORDER BY time_of_day;
