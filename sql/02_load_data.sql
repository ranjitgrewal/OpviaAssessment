#sample data to be inserted into the raw_listings table for testing purposes. 

INSERT INTO raw_listings (raw_id, source, scraped_at, payload)
SELECT
    UUID_STRING(),
    'machinio',
    CURRENT_TIMESTAMP(),
    PARSE_JSON('{
        "price_INR": "91",
        "category": "construction",
        "location": "St. Cloud, FL",
        "url": "https://www.machinio.com/construction?conditions%5B%5D=used&currency=INR&page=6&sortby=price_asc",
        "timestamp": "2026-02-10T19:02:43.492Z",
        "year": "2007",
        "product": "PUTZMEISTER TK 40 CONCRETE PUMP FOR SALE Concrete Pumps"
    }');

MERGE INTO dim_product d
USING (
    SELECT DISTINCT
        payload:product::STRING     AS product_name,
        payload:category::STRING    AS category,
        payload:year::NUMBER        AS year,
        HASH(
            LOWER(TRIM(payload:product::STRING)),
            LOWER(TRIM(payload:category::STRING))
        ) AS product_hash
    FROM raw_listings
) s
ON d.product_hash = s.product_hash
WHEN NOT MATCHED THEN
INSERT (product_name, category, year, product_hash, created_at)
VALUES (s.product_name, s.category, s.year, s.product_hash, CURRENT_TIMESTAMP());


INSERT INTO fact_listing (
    product_key,
    location_key,
    price_inr,
    listing_url,
    scraped_date
)
SELECT
    p.product_key,
    l.location_key,
    TRY_TO_NUMBER(r.payload:price_INR::STRING),
    r.payload:url::STRING,
    CAST(r.payload:timestamp::TIMESTAMP AS DATE)
FROM raw_listings r
JOIN dim_product p
    ON p.product_hash = HASH(
        LOWER(TRIM(r.payload:product::STRING)),
        LOWER(TRIM(r.payload:category::STRING))
    )
JOIN dim_location l
    ON l.location_hash = HASH(
        LOWER(TRIM(r.payload:location::STRING))
    );
