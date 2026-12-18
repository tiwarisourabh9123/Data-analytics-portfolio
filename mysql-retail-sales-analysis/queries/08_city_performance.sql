-- 08  Geographic performance
-- Question : Which states and cities generate the most revenue, and who leads each state?
-- Skills   : DENSE_RANK() over partitions, multi-level aggregation
USE retail_db;

SELECT  c.state,
        COUNT(DISTINCT c.customer_id)                AS customers,
        ROUND(SUM(s.revenue), 0)                     AS revenue,
        ROUND(SUM(s.revenue) / COUNT(DISTINCT c.customer_id), 0) AS revenue_per_customer
FROM    vw_sales s
JOIN    customers c ON c.customer_id = s.customer_id
GROUP BY c.state
ORDER BY revenue DESC
LIMIT 8;

-- Top city within every state (ties allowed)
WITH city_rev AS (
    SELECT c.state, c.city, ROUND(SUM(s.revenue), 0) AS revenue
    FROM   vw_sales s
    JOIN   customers c ON c.customer_id = s.customer_id
    GROUP BY c.state, c.city
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY state ORDER BY revenue DESC) AS rnk
    FROM   city_rev
)
SELECT state, city AS top_city, revenue
FROM   ranked
WHERE  rnk = 1
ORDER BY revenue DESC;
