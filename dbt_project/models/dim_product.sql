{{ config(materialized='incremental', unique_key='product_hash') }}

SELECT DISTINCT
    {{ generate_hash(['product_name', 'category']) }} AS product_hash,
    product_name,
    category,
    year,
    CURRENT_TIMESTAMP AS created_at
FROM {{ ref('stg_raw_listings') }}

{% if is_incremental() %}
WHERE product_name IS NOT NULL
{% endif %}
