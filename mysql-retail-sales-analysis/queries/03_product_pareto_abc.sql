-- 03  Product Pareto (80/20) and ABC classification
-- Question : Which products drive most of the revenue?
-- Skills   : SUM() OVER for cumulative share, CASE, ranking
USE retail_db;

WITH product_rev AS (
    SELECT  product_name, category, ROUND(SUM(revenue), 0) AS revenue
    FROM    vw_sales
    GROUP BY product_id, product_name, category
),
ranked AS (
    SELECT  *,
            RANK() OVER (ORDER BY revenue DESC)                                      AS revenue_rank,
            100 * SUM(revenue) OVER (ORDER BY revenue DESC ROWS UNBOUNDED PRECEDING)
                / SUM(revenue) OVER ()                                               AS cum_share
    FROM    product_rev
)
SELECT  revenue_rank,
        product_name,
        category,
        revenue,
        ROUND(cum_share, 1) AS cumulative_pct,
        CASE WHEN cum_share <= 70 THEN 'A'
             WHEN cum_share <= 90 THEN 'B'
             ELSE 'C' END   AS abc_class
FROM    ranked
ORDER BY revenue_rank;

-- How many products make up each class?
WITH product_rev AS (
    SELECT product_id, SUM(revenue) AS revenue FROM vw_sales GROUP BY product_id
),
ranked AS (
    SELECT revenue,
           100 * SUM(revenue) OVER (ORDER BY revenue DESC ROWS UNBOUNDED PRECEDING)
               / SUM(revenue) OVER () AS cum_share
    FROM   product_rev
)
SELECT  CASE WHEN cum_share <= 70 THEN 'A' WHEN cum_share <= 90 THEN 'B' ELSE 'C' END AS abc_class,
        COUNT(*)                           AS products,
        ROUND(100 * SUM(revenue) / (SELECT SUM(revenue) FROM product_rev), 1) AS revenue_share_pct
FROM    ranked
GROUP BY abc_class
ORDER BY abc_class;
