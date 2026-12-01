SELECT
    strftime(transaction_date, '%Y-%m') AS trade_month,
    COUNT(*) AS total_trades,
    SUM(quantity) AS total_shares,
    SUM(quantity * unit_price) AS total_volume
FROM {{ ref('fact_transactions') }}
GROUP BY trade_month
ORDER BY trade_month