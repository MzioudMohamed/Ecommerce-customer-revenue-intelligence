
-- =====================================================
-- CLEAN LAYER: NULL VALUE AUDIT
-- =====================================================

-- Customers
SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL) AS null_unique_id
FROM clean.customers;

-- Orders
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS null_purchase_date
FROM clean.orders;

-- Order items
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS null_product_id,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS null_seller_id,
    COUNT(*) FILTER (WHERE price IS NULL) AS null_price
FROM clean.order_items;

-- Payments
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS null_payment_value
FROM clean.order_payments;

-- Products
SELECT
    COUNT(*) FILTER (WHERE product_id IS NULL) AS null_product_id,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS null_category,
    COUNT(*) FILTER (WHERE product_weight_g IS NULL) AS null_weight
FROM clean.products;

-- Sellers
SELECT
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS null_seller_id
FROM clean.sellers;
