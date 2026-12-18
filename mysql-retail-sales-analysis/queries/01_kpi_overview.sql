-- 01  KPI overview
-- Question : What does the business look like at a glance?
-- Skills   : aggregation, conditional aggregation, joins on a view
USE retail_db;

SELECT  COUNT(DISTINCT order_id)                         AS completed_orders,
        COUNT(DISTINCT customer_id)                      AS active_customers,
        SUM(quantity)                                    AS units_sold,
        ROUND(SUM(revenue), 0)                           AS revenue,
        ROUND(SUM(profit), 0)                            AS profit,
        ROUND(100 * SUM(profit) / SUM(revenue), 1)       AS profit_margin_pct,
        ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 0) AS avg_order_value
FROM    vw_sales;

-- Order outcome split (all orders, not only delivered)
SELECT  status,
        COUNT(*)                                             AS orders,
        ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS pct_of_orders
FROM    orders
GROUP BY status
ORDER BY orders DESC;
