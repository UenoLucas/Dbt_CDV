SELECT
    ft.client_id,
    dc.name,
    ft.asset_ticker,
    SUM(CASE WHEN ft.operation = 'BUY' THEN ft.quantity ELSE 0 END) AS bought_shares,
    SUM(CASE WHEN ft.operation = 'SELL' THEN ft.quantity ELSE 0 END) AS sold_shares,
    SUM(ft.signed_quantity) AS net_quantity,
    SUM(ft.signed_value) AS net_value
FROM {{ ref('fact_transactions') }} ft
INNER JOIN {{ ref('dim_clients') }} dc
    ON ft.client_id = dc.client_id
GROUP BY ft.client_id, dc.name, ft.asset_ticker
ORDER BY dc.name
