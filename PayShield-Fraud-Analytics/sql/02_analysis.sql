USE payshield;

-- Overall fraud rate
SELECT COUNT(*) AS txns, SUM(is_fraud) AS frauds,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_pct
FROM transactions;

-- Fraud by hour of day
SELECT HOUR(txn_time) AS hr, ROUND(100.0 * AVG(is_fraud), 2) AS fraud_pct
FROM transactions GROUP BY HOUR(txn_time) ORDER BY hr;

-- Fraud by merchant category
SELECT m.category, SUM(t.is_fraud) AS frauds,
       ROUND(100.0 * AVG(t.is_fraud), 2) AS fraud_pct
FROM transactions t JOIN merchants m ON m.merchant_id = t.merchant_id
GROUP BY m.category ORDER BY fraud_pct DESC;

-- Top 10 customers by fraud amount (CTE + window function)
WITH losses AS (
  SELECT customer_id, SUM(amount) AS fraud_amount
  FROM transactions WHERE is_fraud = 1 GROUP BY customer_id)
SELECT customer_id, fraud_amount,
       RANK() OVER (ORDER BY fraud_amount DESC) AS risk_rank
FROM losses ORDER BY risk_rank LIMIT 10;
