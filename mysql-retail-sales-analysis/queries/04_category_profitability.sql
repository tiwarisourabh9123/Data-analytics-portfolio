-- 04  Category profitability and discount impact
-- Question : Which categories earn the most profit, and do discounts hurt margin?
-- Skills   : grouping, ratios, bucketing with CASE
USE retail_db;

SELECT  category,
        ROUND(SUM(revenue), 0)                      AS revenue,
        ROUND(SUM(profit), 0)                       AS profit,
        ROUND(100 * SUM(profit) / SUM(revenue), 1)  AS margin_pct,
        ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM    vw_sales
GROUP BY category
ORDER BY profit DESC;

-- Margin by discount level
SELECT  CASE WHEN discount_pct = 0  THEN '0%  (no discount)'
             WHEN discount_pct <= 10 THEN '5-10%'
             ELSE '15-20%' END                      AS discount_band,
        COUNT(*)                                    AS items_sold,
        ROUND(SUM(revenue), 0)                      AS revenue,
        ROUND(100 * SUM(profit) / SUM(revenue), 1)  AS margin_pct
FROM    vw_sales
GROUP BY CASE WHEN discount_pct = 0  THEN '0%  (no discount)'
              WHEN discount_pct <= 10 THEN '5-10%'
              ELSE '15-20%' END
ORDER BY margin_pct DESC;

-- Best product inside each category
WITH p AS (
    SELECT category, product_name, ROUND(SUM(profit), 0) AS profit,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY SUM(profit) DESC) AS rn
    FROM   vw_sales
    GROUP BY category, product_id, product_name
)
SELECT category, product_name AS top_product_by_profit, profit
FROM   p
WHERE  rn = 1
ORDER BY profit DESC;
