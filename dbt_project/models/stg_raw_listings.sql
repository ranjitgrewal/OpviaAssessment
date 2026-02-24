WITH source AS (

    SELECT
        raw_id,
        source,
        scraped_at,
        payload
    FROM {{ source('raw', 'raw_listings') }}

),

parsed AS (

    SELECT
        raw_id,
        source,
        scraped_at,

        payload:product::STRING      AS product_name,
        payload:category::STRING     AS category,
        payload:location::STRING     AS location,
        payload:year::NUMBER         AS year,
        TRY_TO_NUMBER(payload:price_INR::STRING) AS price_inr,
        payload:url::STRING          AS listing_url,
        payload:timestamp::TIMESTAMP AS listing_ts

    FROM source
)

SELECT * FROM parsed;
