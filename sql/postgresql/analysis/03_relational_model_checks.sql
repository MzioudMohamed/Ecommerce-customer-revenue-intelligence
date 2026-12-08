
-- =====================================================
-- RELATIONAL MODEL: KEY VALIDATION
-- =====================================================

-- 1. Customers
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS distinct_customer_ids
FROM clean.customers;

-- 2. Orders
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_order_ids
FROM clean.orders;

-- 3. Order items: composite key
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, order_item_id)) AS distinct_keys
FROM clean.order_items;

-- 4. Payments: composite key
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, payment_sequential)) AS distinct_keys
FROM clean.order_payments;

-- 5. Products
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS distinct_product_ids
FROM clean.products;

-- 6. Sellers
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS distinct_seller_ids
FROM clean.sellers;

-- 7. Category translation
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_category_name) AS distinct_categories
FROM clean.category_translation;

-- 8. Foreign key: orders -> customers
SELECT COUNT(*) AS orphan_orders
FROM clean.orders o
LEFT JOIN clean.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 9. Foreign key: order_items -> orders
SELECT COUNT(*) AS orphan_order_items
FROM clean.order_items i
LEFT JOIN clean.orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 10. Foreign key: order_items -> products
SELECT COUNT(*) AS orphan_products
FROM clean.order_items i
LEFT JOIN clean.products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 11. Foreign key: order_items -> sellers
SELECT COUNT(*) AS orphan_sellers
FROM clean.order_items i
LEFT JOIN clean.sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;
