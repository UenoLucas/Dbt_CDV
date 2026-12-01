WITH transactions AS (
    SELECT
        {{ trim_to_null('transaction_id') }} AS transaction_id,
        {{ trim_to_null('client_id') }} AS client_id,
        NULLIF(UPPER(TRIM(CAST(asset_ticker AS VARCHAR))), '') AS asset_ticker,
        UPPER(TRIM(CAST(operation AS VARCHAR))) AS operation,
        TRY_CAST(quantity AS BIGINT) AS quantity,
        TRY_CAST(unit_price AS DECIMAL(18, 2)) AS unit_price,
        TRY_CAST(transaction_date AS DATE) AS transaction_date
    FROM {{ ref('transactions') }}
)

SELECT
    transaction_id,
    client_id,
    asset_ticker,
    operation,
    quantity,
    unit_price,
    transaction_date
FROM transactions
WHERE transaction_id IS NOT NULL
    AND client_id IS NOT NULL
    AND asset_ticker IS NOT NULL
    AND unit_price > 0
    AND quantity > 0
