-- 05  RFM customer segmentation
-- Question : Who are our best customers, and who is about to churn?
-- Skills   : CTEs, NTILE(), DATEDIFF, multi-step logic, CASE-based rules
-- Recency is measured against the last order date in the data (2024-12-31).
USE retail_db;

WITH customer_metrics AS (
    SELECT  customer_id,
            DATEDIFF('2024-12-31', MAX(order_date)) AS recency_days,
            COUNT(DISTINCT order_id)                AS frequency,
            ROUND(SUM(revenue), 0)                  AS monetary
    FROM    vw_sales
    GROUP BY customer_id
),
scored AS (
    SELECT  *,
            6 - NTILE(5) OVER (ORDER BY recency_days)    AS r_score,   -- recent = 5
            NTILE(5) OVER (ORDER BY frequency, monetary) AS f_score,
            NTILE(5) OVER (ORDER BY monetary)            AS m_score
    FROM    customer_metrics
),
segmented AS (
    SELECT  *,
            CASE WHEN r_score >= 4 AND f_score >= 4                   THEN 'Champions'
                 WHEN r_score >= 3 AND f_score >= 3                   THEN 'Loyal'
                 WHEN r_score >= 4 AND f_score <= 2                   THEN 'New / Promising'
                 WHEN r_score <= 2 AND f_score >= 4                   THEN 'At Risk (high value)'
                 WHEN r_score <= 2 AND f_score <= 2                   THEN 'Lost / Hibernating'
                 ELSE 'Needs Attention' END AS segment
    FROM    scored
)
SELECT  segment,
        COUNT(*)                                          AS customers,
        ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)  AS pct_customers,
        ROUND(AVG(recency_days), 0)                       AS avg_recency_days,
        ROUND(AVG(frequency), 1)                          AS avg_orders,
        ROUND(SUM(monetary), 0)                           AS revenue,
        ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM    segmented
GROUP BY segment
ORDER BY revenue DESC;
