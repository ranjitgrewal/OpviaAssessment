CREATE OR REPLACE TABLE raw_listings (
    raw_id        STRING,        -- UUID from scraper
    source        STRING,        -- e.g. "machinio"
    scraped_at    TIMESTAMP,
    payload       VARIANT
);

CREATE OR REPLACE TABLE dim_product (
    product_key    NUMBER AUTOINCREMENT,
    product_name   STRING,
    category       STRING,
    year           NUMBER,
    product_hash   STRING,
    created_at     TIMESTAMP
);

CREATE OR REPLACE TABLE fact_listing (
    listing_key    NUMBER AUTOINCREMENT,
    product_key    NUMBER,
    location_key   NUMBER,
    price_inr      NUMBER(10,2),
    listing_url    STRING,
    scraped_date   DATE
);
