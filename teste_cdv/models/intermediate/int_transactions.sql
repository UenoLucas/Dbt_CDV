SELECT
    t.transaction_id,
    t.client_id,
    t.asset_ticker,
    t.operation,
    t.quantity,
    t.unit_price,
    t.transaction_date,
    c.state AS client_state,
    CASE
        WHEN t.operation = 'BUY' THEN t.quantity
        WHEN t.operation = 'SELL' THEN -t.quantity
    END AS signed_quantity,
    signed_quantity * t.unit_price AS signed_value
FROM {{ ref('stg_transactions') }} AS t
INNER JOIN {{ ref('stg_clients') }} AS c
    ON t.client_id = c.client_id
