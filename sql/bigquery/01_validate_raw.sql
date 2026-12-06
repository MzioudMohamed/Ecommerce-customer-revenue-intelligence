
-- =====================================================
-- RAW LAYER - DATA VALIDATION
-- Project: ecommerce-customer-revenue
-- =====================================================

-- 1. Row counts for all source tables
SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM `ecommerce-customer-revenue.raw.customers`

UNION ALL
SELECT 'geolocation', COUNT(*)
FROM `ecommerce-customer-revenue.raw.geolocation`

UNION ALL
SELECT 'order_items', COUNT(*)
FROM `ecommerce-customer-revenue.raw.order_items`

UNION ALL
SELECT 'order_payments', COUNT(*)
FROM `ecommerce-customer-revenue.raw.order_payments`

UNION ALL
SELECT 'order_reviews', COUNT(*)
FROM `ecommerce-customer-revenue.raw.order_reviews`

UNION ALL
SELECT 'orders', COUNT(*)
FROM `ecommerce-customer-revenue.raw.orders`

UNION ALL
SELECT 'products', COUNT(*)
FROM `ecommerce-customer-revenue.raw.products`

UNION ALL
SELECT 'sellers', COUNT(*)
FROM `ecommerce-customer-revenue.raw.sellers`

UNION ALL
SELECT 'category_translation', COUNT(*)
FROM `ecommerce-customer-revenue.raw.category_translation`

ORDER BY table_name;


-- Check duplicate order IDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_order_ids
FROM `ecommerce-customer-revenue.raw.orders`;

-- Check null customer IDs
SELECT
    COUNTIF(customer_id IS NULL) AS null_customer_ids
FROM `ecommerce-customer-revenue.raw.customers`;

-- Check negative prices
SELECT
    COUNTIF(SAFE_CAST(price AS NUMERIC) < 0) AS negative_prices,
    COUNTIF(SAFE_CAST(freight_value AS NUMERIC) < 0) AS negative_freight
FROM `ecommerce-customer-revenue.raw.order_items`;
