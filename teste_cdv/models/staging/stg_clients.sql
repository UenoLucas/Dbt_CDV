WITH clients AS (
    SELECT
        {{ trim_to_null('client_id') }} AS client_id,
        {{ trim_to_null('name') }} AS name,
        {{ trim_to_null('city') }} AS city,
        NULLIF(UPPER(TRIM(CAST(state AS VARCHAR))), '') AS state,
        TRY_CAST(created_at AS DATE) AS created_at
    FROM {{ ref('clients') }}
)

SELECT
    client_id,
    name,
    city,
    state,
    created_at
FROM clients
WHERE client_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY client_id
    ORDER BY (city IS NOT NULL) DESC, created_at DESC NULLS LAST,
        name ASC NULLS LAST, city ASC NULLS LAST, state ASC NULLS LAST
) = 1
