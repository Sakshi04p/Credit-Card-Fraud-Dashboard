USE fraud_db;

SELECT
    COUNT(*)                                            AS total_txns,
    SUM(is_fraud)                                       AS fraud_txns,
    ROUND(100 * SUM(is_fraud) / COUNT(*), 3)            AS fraud_rate_pct,
    ROUND(SUM(amt), 2)                                  AS total_amount,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amt END), 2)  AS fraud_amount,
    ROUND(AVG(CASE WHEN is_fraud = 1 THEN amt END), 2)  AS avg_fraud_ticket,
    ROUND(AVG(CASE WHEN is_fraud = 0 THEN amt END), 2)  AS avg_legit_ticket
FROM transactions;

-- fraud rate by category 

SELECT category, COUNT(*) as txns, SUM(is_fraud) as fraud_txns, ROUND(100 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM transactions
GROUP BY category
ORDER BY fraud_rate_pct DESC;

-- fraud by hour

SELECT txn_hour, COUNT(*) AS transactions, SUM(is_fraud) AS fraud_txns, ROUND(100 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM transactions_enriched
GROUP BY txn_hour
ORDER BY txn_hour;

-- fraud rate by customer age group

SELECT age_group, COUNT(*) AS transactions, SUM(is_fraud) AS fraud_txns, ROUND(100 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM transactions_enriched
GROUP BY age_group
ORDER BY FIELD(age_group, '<25', '25-34', '35-49', '50-64', '65+');

-- Top 10 merchants by fraud count, with dense_rank (window function)

SELECT *
FROM (
    SELECT
        merchant,
        COUNT(*) AS txns,
        SUM(is_fraud) AS fraud_txns,
        ROUND(100 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct,
        DENSE_RANK() OVER (ORDER BY SUM(is_fraud) DESC) AS fraud_rank
    FROM transactions
    GROUP BY merchant
) ranked
WHERE fraud_rank <= 10
ORDER BY fraud_rank, merchant;

-- Q8. Riskiest states (minimum 1,000 transactions to avoid tiny samples)

SELECT
    state,
    COUNT(*)                                            AS txns,
    SUM(is_fraud)                                       AS fraud_txns,
    ROUND(100 * SUM(is_fraud) / COUNT(*), 2)            AS fraud_rate_pct,
    RANK() OVER (ORDER BY SUM(is_fraud) / COUNT(*) DESC) AS risk_rank
FROM transactions
GROUP BY state
HAVING COUNT(*) >= 1000
ORDER BY risk_rank
LIMIT 10;

-- Q11. High-risk segment: late night (22:00-03:59) AND amount >= $500

WITH tagged AS (
    SELECT
        is_fraud,
        amt,
        CASE WHEN (txn_hour >= 22 OR txn_hour <= 3) AND amt >= 500
             THEN 'High-risk segment' ELSE 'Everything else' END AS segment
    FROM transactions_enriched
)
SELECT
    segment,
    COUNT(*)                                            AS txns,
    SUM(is_fraud)                                       AS fraud_txns,
    ROUND(100 * SUM(is_fraud) / COUNT(*), 2)            AS fraud_rate_pct,
    ROUND(100 * SUM(is_fraud) / SUM(SUM(is_fraud)) OVER (), 2) AS pct_of_all_fraud
FROM tagged
GROUP BY segment;




