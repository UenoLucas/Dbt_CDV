SELECT
    client_id,
    name,
    city,
    state,
    created_at
FROM {{ ref('stg_clients') }}
