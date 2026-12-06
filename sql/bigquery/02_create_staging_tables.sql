
-- =========================================================
-- BIGQUERY - STAGING LAYER
-- Project: ecommerce-customer-revenue
-- Source: raw
-- Destination: staging
-- =========================================================

-- 1. CUSTOMERS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.customers` AS
SELECT
  CAST(customer_id AS STRING) AS customer_id,
  CAST(customer_unique_id AS STRING) AS customer_unique_id,
  LPAD(CAST(customer_zip_code_prefix AS STRING), 5, '0')
    AS customer_zip_code_prefix,
  TRIM(CAST(customer_city AS STRING)) AS customer_city,
  UPPER(TRIM(CAST(customer_state AS STRING))) AS customer_state
FROM `ecommerce-customer-revenue.raw.customers`;


-- 2. GEOLOCATION
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.geolocation` AS
SELECT
  LPAD(CAST(geolocation_zip_code_prefix AS STRING), 5, '0')
    AS geolocation_zip_code_prefix,
  SAFE_CAST(geolocation_lat AS FLOAT64) AS geolocation_lat,
  SAFE_CAST(geolocation_lng AS FLOAT64) AS geolocation_lng,
  TRIM(CAST(geolocation_city AS STRING)) AS geolocation_city,
  UPPER(TRIM(CAST(geolocation_state AS STRING))) AS geolocation_state
FROM `ecommerce-customer-revenue.raw.geolocation`;


-- 3. ORDERS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.orders` AS
SELECT
  CAST(order_id AS STRING) AS order_id,
  CAST(customer_id AS STRING) AS customer_id,
  LOWER(TRIM(CAST(order_status AS STRING))) AS order_status,
  SAFE_CAST(order_purchase_timestamp AS TIMESTAMP)
    AS order_purchase_timestamp,
  SAFE_CAST(order_approved_at AS TIMESTAMP)
    AS order_approved_at,
  SAFE_CAST(order_delivered_carrier_date AS TIMESTAMP)
    AS order_delivered_carrier_date,
  SAFE_CAST(order_delivered_customer_date AS TIMESTAMP)
    AS order_delivered_customer_date,
  SAFE_CAST(order_estimated_delivery_date AS TIMESTAMP)
    AS order_estimated_delivery_date
FROM `ecommerce-customer-revenue.raw.orders`;


-- 4. ORDER ITEMS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.order_items` AS
SELECT
  CAST(order_id AS STRING) AS order_id,
  SAFE_CAST(order_item_id AS INT64) AS order_item_id,
  CAST(product_id AS STRING) AS product_id,
  CAST(seller_id AS STRING) AS seller_id,
  SAFE_CAST(shipping_limit_date AS TIMESTAMP)
    AS shipping_limit_date,
  SAFE_CAST(price AS NUMERIC) AS price,
  SAFE_CAST(freight_value AS NUMERIC) AS freight_value
FROM `ecommerce-customer-revenue.raw.order_items`;


-- 5. ORDER PAYMENTS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.order_payments` AS
SELECT
  CAST(order_id AS STRING) AS order_id,
  SAFE_CAST(payment_sequential AS INT64) AS payment_sequential,
  LOWER(TRIM(CAST(payment_type AS STRING))) AS payment_type,
  SAFE_CAST(payment_installments AS INT64) AS payment_installments,
  SAFE_CAST(payment_value AS NUMERIC) AS payment_value
FROM `ecommerce-customer-revenue.raw.order_payments`;


-- 6. ORDER REVIEWS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.order_reviews` AS
SELECT
  CAST(review_id AS STRING) AS review_id,
  CAST(order_id AS STRING) AS order_id,
  SAFE_CAST(review_score AS INT64) AS review_score,
  CAST(review_comment_title AS STRING) AS review_comment_title,
  CAST(review_comment_message AS STRING) AS review_comment_message,
  SAFE_CAST(review_creation_date AS TIMESTAMP)
    AS review_creation_date,
  SAFE_CAST(review_answer_timestamp AS TIMESTAMP)
    AS review_answer_timestamp
FROM `ecommerce-customer-revenue.raw.order_reviews`;


-- 7. PRODUCTS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.products` AS
SELECT
  CAST(product_id AS STRING) AS product_id,
  CAST(product_category_name AS STRING) AS product_category_name,
  SAFE_CAST(product_name_lenght AS INT64) AS product_name_length,
  SAFE_CAST(product_description_lenght AS INT64)
    AS product_description_length,
  SAFE_CAST(product_photos_qty AS INT64) AS product_photos_qty,
  SAFE_CAST(product_weight_g AS NUMERIC) AS product_weight_g,
  SAFE_CAST(product_length_cm AS NUMERIC) AS product_length_cm,
  SAFE_CAST(product_height_cm AS NUMERIC) AS product_height_cm,
  SAFE_CAST(product_width_cm AS NUMERIC) AS product_width_cm
FROM `ecommerce-customer-revenue.raw.products`;


-- 8. SELLERS
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.sellers` AS
SELECT
  CAST(seller_id AS STRING) AS seller_id,
  LPAD(CAST(seller_zip_code_prefix AS STRING), 5, '0')
    AS seller_zip_code_prefix,
  TRIM(CAST(seller_city AS STRING)) AS seller_city,
  UPPER(TRIM(CAST(seller_state AS STRING))) AS seller_state
FROM `ecommerce-customer-revenue.raw.sellers`;


-- 9. CATEGORY TRANSLATION
CREATE OR REPLACE TABLE
  `ecommerce-customer-revenue.staging.category_translation` AS

SELECT
  TRIM(CAST(string_field_0 AS STRING)) AS product_category_name,
  TRIM(CAST(string_field_1 AS STRING)) AS product_category_name_english

FROM `ecommerce-customer-revenue.raw.category_translation`
WHERE string_field_0 != 'product_category_name';
