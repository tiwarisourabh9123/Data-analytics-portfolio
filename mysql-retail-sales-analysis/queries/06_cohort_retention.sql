-- 06  Monthly cohort retention
-- Question : Of the customers who first bought in a given month, how many come back?
-- Skills   : CTEs, MIN() per group, PERIOD_DIFF, self-referencing ratios
USE retail_db;

WITH first_order AS (
    SELECT customer_id, DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month
    FROM   vw_sales
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT customer_id, DATE_FORMAT(order_date, '%Y-%m') AS active_month
    FROM   vw_sales
),
cohort_counts AS (
    SELECT  f.cohort_month,
            PERIOD_DIFF(REPLACE(a.active_month, '-', ''), REPLACE(f.cohort_month, '-', '')) AS months_since,
            COUNT(*) AS customers
    FROM    first_order f
    JOIN    activity a ON a.customer_id = f.customer_id
    GROUP BY f.cohort_month, months_since
)
SELECT  c.cohort_month,
        MAX(CASE WHEN c.months_since = 0 THEN c.customers END)                                    AS cohort_size,
        ROUND(100 * MAX(CASE WHEN c.months_since = 1 THEN c.customers END) / MAX(CASE WHEN c.months_since = 0 THEN c.customers END), 1) AS m1_pct,
        ROUND(100 * MAX(CASE WHEN c.months_since = 2 THEN c.customers END) / MAX(CASE WHEN c.months_since = 0 THEN c.customers END), 1) AS m2_pct,
        ROUND(100 * MAX(CASE WHEN c.months_since = 3 THEN c.customers END) / MAX(CASE WHEN c.months_since = 0 THEN c.customers END), 1) AS m3_pct,
        ROUND(100 * MAX(CASE WHEN c.months_since = 6 THEN c.customers END) / MAX(CASE WHEN c.months_since = 0 THEN c.customers END), 1) AS m6_pct
FROM    cohort_counts c
WHERE   c.cohort_month BETWEEN '2023-01' AND '2024-06'
GROUP BY c.cohort_month
ORDER BY c.cohort_month;
