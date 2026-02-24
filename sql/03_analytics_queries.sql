#top 10 most expensive products in INR
SELECT
    payload:product::string AS product,
    TRY_TO_NUMBER(payload:price_INR) AS price_inr
FROM {{ source('raw', 'raw_listings') }}
WHERE TRY_TO_NUMBER(payload:price_INR) IS NOT NULL
ORDER BY price_inr DESC
LIMIT 10;

#average price of products by day in INR
{{ config(materialized='view') }}

SELECT
    DATE(scraped_at) AS day,
    COUNT(*) AS total_listings,
    AVG(TRY_TO_NUMBER(payload:price_INR)) AS avg_price_inr,
FROM {{ source('raw', 'raw_listings') }}
WHERE TRY_TO_NUMBER(payload:price_INR) IS NOT NULL
GROUP BY day
ORDER BY day;

#average price of products by location in INR
{{ config(materialized='view') }}

SELECT
    TRIM(SPLIT(payload:location::string, ',')[-1]) AS country_or_region,
    COUNT(*) AS total_listings,
    AVG(TRY_TO_NUMBER(payload:price_INR)) AS avg_price_inr,
FROM {{ source('raw', 'raw_listings') }}
WHERE payload:location IS NOT NULL
GROUP BY country_or_region
ORDER BY total_listings DESC;
