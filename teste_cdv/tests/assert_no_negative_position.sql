{{ config(severity='warn') }}

SELECT
    client_id,
    asset_ticker,
    net_quantity,
    net_value
FROM {{ ref('mart_client_portfolio') }}
WHERE net_quantity < 0
