
-- ============================================================
-- PROJECT: E-commerce Customer & Revenue Intelligence
-- DATABASE: Olist
-- SCHEMA: clean
-- FILE: 03_create_clean_tables.sql
-- DESCRIPTION: Create and transform all clean tables
-- ============================================================


-- ============================================================
-- 1. CUSTOMERS
-- ============================================================

DROP TABLE IF EXISTS clean.customers;

CREATE TABLE clean.customers AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM staging.customers;


-- ============================================================
-- 2. GEOLOCATION
-- ============================================================

DROP TABLE IF EXISTS clean.geolocation;

CREATE TABLE clean.geolocation AS
SELECT
    geolocation_zip_code_prefix,

    NULLIF(TRIM(geolocation_lat), '')::NUMERIC(12,8)
        AS geolocation_lat,

    NULLIF(TRIM(geolocation_lng), '')::NUMERIC(12,8)
        AS geolocation_lng,

    geolocation_city,
    geolocation_state

FROM staging.geolocation;


-- ============================================================
-- 3. ORDERS
-- ============================================================

DROP TABLE IF EXISTS clean.orders;

CREATE TABLE clean.orders AS
SELECT
    order_id,
    customer_id,
    order_status,

    NULLIF(TRIM(order_purchase_timestamp), '')::TIMESTAMP
        AS order_purchase_timestamp,

    NULLIF(TRIM(order_approved_at), '')::TIMESTAMP
        AS order_approved_at,

    NULLIF(TRIM(order_delivered_carrier_date), '')::TIMESTAMP
        AS order_delivered_carrier_date,

    NULLIF(TRIM(order_delivered_customer_date), '')::TIMESTAMP
        AS order_delivered_customer_date,

    NULLIF(TRIM(order_estimated_delivery_date), '')::TIMESTAMP
        AS order_estimated_delivery_date

FROM staging.orders;


-- ============================================================
-- 4. ORDER ITEMS
-- ============================================================

DROP TABLE IF EXISTS clean.order_items;

CREATE TABLE clean.order_items AS
SELECT
    order_id,

    NULLIF(TRIM(order_item_id), '')::INTEGER
        AS order_item_id,

    product_id,
    seller_id,

    NULLIF(TRIM(shipping_limit_date), '')::TIMESTAMP
        AS shipping_limit_date,

    NULLIF(TRIM(price), '')::NUMERIC(12,2)
        AS price,

    NULLIF(TRIM(freight_value), '')::NUMERIC(12,2)
        AS freight_value

FROM staging.order_items;


-- ============================================================
-- 5. ORDER PAYMENTS
-- ============================================================

DROP TABLE IF EXISTS clean.order_payments;

CREATE TABLE clean.order_payments AS
SELECT
    order_id,

    NULLIF(TRIM(payment_sequential), '')::INTEGER
        AS payment_sequential,

    payment_type,

    NULLIF(TRIM(payment_installments), '')::INTEGER
        AS payment_installments,

    NULLIF(TRIM(payment_value), '')::NUMERIC(12,2)
        AS payment_value

FROM staging.order_payments;


-- ============================================================
-- 6. ORDER REVIEWS
-- ============================================================

DROP TABLE IF EXISTS clean.order_reviews;

CREATE TABLE clean.order_reviews AS
SELECT
    review_id,
    order_id,

    NULLIF(TRIM(review_score), '')::SMALLINT
        AS review_score,

    review_comment_title,
    review_comment_message,

    NULLIF(TRIM(review_creation_date), '')::TIMESTAMP
        AS review_creation_date,

    NULLIF(TRIM(review_answer_timestamp), '')::TIMESTAMP
        AS review_answer_timestamp

FROM staging.order_reviews;


-- ============================================================
-- 7. PRODUCTS
-- ============================================================

DROP TABLE IF EXISTS clean.products;

CREATE TABLE clean.products AS
SELECT
    product_id,
    product_category_name,

    NULLIF(TRIM(product_name_lenght), '')::INTEGER
        AS product_name_length,

    NULLIF(TRIM(product_description_lenght), '')::INTEGER
        AS product_description_length,

    NULLIF(TRIM(product_photos_qty), '')::INTEGER
        AS product_photos_qty,

    NULLIF(TRIM(product_weight_g), '')::NUMERIC(12,2)
        AS product_weight_g,

    NULLIF(TRIM(product_length_cm), '')::NUMERIC(12,2)
        AS product_length_cm,

    NULLIF(TRIM(product_height_cm), '')::NUMERIC(12,2)
        AS product_height_cm,

    NULLIF(TRIM(product_width_cm), '')::NUMERIC(12,2)
        AS product_width_cm

FROM staging.products;


-- ============================================================
-- 8. SELLERS
-- ============================================================

DROP TABLE IF EXISTS clean.sellers;

CREATE TABLE clean.sellers AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM staging.sellers;


-- ============================================================
-- 9. CATEGORY TRANSLATION
-- ============================================================

DROP TABLE IF EXISTS clean.category_translation;

CREATE TABLE clean.category_translation AS
SELECT
    product_category_name,
    product_category_name_english
FROM staging.category_translation;


-- ============================================================
-- 10. VALIDATION: ROW COUNTS
-- ============================================================

SELECT
    'customers' AS table_name,
    (SELECT COUNT(*) FROM staging.customers) AS staging_rows,
    (SELECT COUNT(*) FROM clean.customers) AS clean_rows

UNION ALL

SELECT
    'geolocation',
    (SELECT COUNT(*) FROM staging.geolocation),
    (SELECT COUNT(*) FROM clean.geolocation)

UNION ALL

SELECT
    'orders',
    (SELECT COUNT(*) FROM staging.orders),
    (SELECT COUNT(*) FROM clean.orders)

UNION ALL

SELECT
    'order_items',
    (SELECT COUNT(*) FROM staging.order_items),
    (SELECT COUNT(*) FROM clean.order_items)

UNION ALL

SELECT
    'order_payments',
    (SELECT COUNT(*) FROM staging.order_payments),
    (SELECT COUNT(*) FROM clean.order_payments)

UNION ALL

SELECT
    'order_reviews',
    (SELECT COUNT(*) FROM staging.order_reviews),
    (SELECT COUNT(*) FROM clean.order_reviews)

UNION ALL

SELECT
    'products',
    (SELECT COUNT(*) FROM staging.products),
    (SELECT COUNT(*) FROM clean.products)

UNION ALL

SELECT
    'sellers',
    (SELECT COUNT(*) FROM staging.sellers),
    (SELECT COUNT(*) FROM clean.sellers)

UNION ALL

SELECT
    'category_translation',
    (SELECT COUNT(*) FROM staging.category_translation),
    (SELECT COUNT(*) FROM clean.category_translation)

ORDER BY table_name;


-- ============================================================
-- 11. VALIDATION: IMPORTANT NULL VALUES
-- ============================================================

SELECT
    'orders' AS table_name,
    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS null_count
FROM clean.orders

UNION ALL

SELECT
    'order_items',
    COUNT(*) FILTER (
        WHERE price IS NULL OR freight_value IS NULL
    )
FROM clean.order_items

UNION ALL

SELECT
    'order_payments',
    COUNT(*) FILTER (
        WHERE payment_value IS NULL
    )
FROM clean.order_payments

UNION ALL

SELECT
    'products',
    COUNT(*) FILTER (
        WHERE product_weight_g IS NULL
    )
FROM clean.products;


-- ============================================================
-- END OF SCRIPT
-- ============================================================
