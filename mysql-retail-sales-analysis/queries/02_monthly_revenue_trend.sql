-- 02  Monthly revenue, growth and moving average
-- Question : How is revenue trending, and how strong is the festive season?
-- Skills   : CTE, LAG(), running total with SUM() OVER, moving average frame
USE retail_db;

WITH monthly AS (
    SELECT  DATE_FORMAT(order_date, '%Y-%m') AS ym,
            ROUND(SUM(revenue), 0)           AS revenue,
            COUNT(DISTINCT order_id)         AS orders
    FROM    vw_sales
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT  ym,
        revenue,
        orders,
        ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY ym))
                  / LAG(revenue) OVER (ORDER BY ym), 1)                         AS mom_growth_pct,
        ROUND(AVG(revenue) OVER (ORDER BY ym ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m,
        SUM(revenue) OVER (PARTITION BY LEFT(ym, 4) ORDER BY ym)                AS ytd_revenue
FROM    monthly
ORDER BY ym;

-- Year-over-year comparison for the same month
WITH monthly AS (
    SELECT  YEAR(order_date) AS yr, MONTH(order_date) AS mth, ROUND(SUM(revenue), 0) AS revenue
    FROM    vw_sales
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT  cur.mth                                              AS month_no,
        prev.revenue                                         AS revenue_2023,
        cur.revenue                                          AS revenue_2024,
        ROUND(100 * (cur.revenue - prev.revenue) / prev.revenue, 1) AS yoy_growth_pct
FROM    monthly cur
JOIN    monthly prev ON prev.mth = cur.mth AND prev.yr = cur.yr - 1
WHERE   cur.yr = 2024
ORDER BY cur.mth;
