{{ config(materialized='incremental', incremental_strategy='merge', unique_key='transaction_id') }}

SELECT
    transaction_id,
    client_id,
    asset_ticker,
    operation,
    quantity,
    unit_price,
    transaction_date,
    client_state,
    signed_quantity,
    signed_value
FROM {{ ref('int_transactions') }}
{% if is_incremental() %}
WHERE transaction_date >= (
    SELECT COALESCE(MAX(transaction_date), DATE '-infinity')
    FROM {{ this }}
)
    OR transaction_date IS NULL
{% endif %}
