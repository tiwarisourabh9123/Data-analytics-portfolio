-- 07  Market-basket analysis (products bought together)
-- Question : Which products are bought together far more often than chance (lift > 1)?
-- Skills   : self-join, support / lift calculation, subqueries
USE retail_db;

WITH total AS (
    SELECT COUNT(DISTINCT order_id) AS n FROM vw_sales
),
item_orders AS (
    SELECT product_id, COUNT(DISTINCT order_id) AS orders_with_item
    FROM   vw_sales
    GROUP BY product_id
),
pairs AS (
    SELECT  a.product_id AS p1, b.product_id AS p2, COUNT(*) AS together
    FROM    vw_sales a
    JOIN    vw_sales b ON a.order_id = b.order_id AND a.product_id < b.product_id
    GROUP BY a.product_id, b.product_id
)
SELECT  pr1.product_name                                   AS product_a,
        pr2.product_name                                   AS product_b,
        pairs.together                                     AS orders_together,
        ROUND(100 * pairs.together / total.n, 2)           AS support_pct,
        ROUND((pairs.together / total.n)
              / ((i1.orders_with_item / total.n) * (i2.orders_with_item / total.n)), 2) AS lift
FROM    pairs
JOIN    total
JOIN    item_orders i1  ON i1.product_id = pairs.p1
JOIN    item_orders i2  ON i2.product_id = pairs.p2
JOIN    products   pr1  ON pr1.product_id = pairs.p1
JOIN    products   pr2  ON pr2.product_id = pairs.p2
WHERE   pairs.together >= 30                -- ignore rare pairs
ORDER BY lift DESC, pairs.together DESC
LIMIT 10;
