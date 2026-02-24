{{ config(materialized='incremental', unique_key='listing_hash') }}

SELECT
    {{ generate_hash(['product_name', 'listing_url']) }} AS listing_hash,

    p.product_hash,
    p.year,
    s.price_inr,
    s.listing_url,
    CAST(s.listing_ts AS DATE) AS listing_date

FROM {{ ref('stg_raw_listings') }} s
JOIN {{ ref('dim_product') }} p
    ON p.product_hash = {{ generate_hash(['s.product_name', 's.category']) }}
