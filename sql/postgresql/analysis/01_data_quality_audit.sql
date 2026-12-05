SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS null_customer_id,
    COUNT(*) FILTER (
        WHERE customer_unique_id IS NULL
    ) AS null_unique_id
FROM staging.customers

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(*) FILTER (WHERE customer_id IS NULL)
FROM staging.orders

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(*) FILTER (WHERE product_id IS NULL)
FROM staging.order_items;

-- Duplicate order IDs
SELECT order_id, COUNT(*)
FROM staging.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Duplicate customer IDs
SELECT customer_id, COUNT(*)
FROM staging.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Duplicate product IDs
SELECT product_id, COUNT(*)
FROM staging.products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Orders without customers
SELECT COUNT(*) AS orphan_orders
FROM staging.orders o
LEFT JOIN staging.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items without orders
SELECT COUNT(*) AS orphan_items
FROM staging.order_items i
LEFT JOIN staging.orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order items without products
SELECT COUNT(*) AS orphan_products
FROM staging.order_items i
LEFT JOIN staging.products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Order items without sellers
SELECT COUNT(*) AS orphan_sellers
FROM staging.order_items i
LEFT JOIN staging.sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Invalid order statuses
SELECT order_status, COUNT(*)
FROM staging.orders
GROUP BY order_status
ORDER BY COUNT(*) DESC;

-- Invalid review scores
SELECT review_score, COUNT(*)
FROM staging.order_reviews
GROUP BY review_score
ORDER BY review_score;

-- Negative product prices
SELECT COUNT(*)
FROM staging.order_items
WHERE price::NUMERIC < 0;

-- Negative freight values
SELECT COUNT(*)
FROM staging.order_items
WHERE freight_value::NUMERIC < 0;

SELECT COUNT(*) AS invalid_date_orders
FROM staging.orders
WHERE order_purchase_timestamp IS NOT NULL
AND order_purchase_timestamp::TIMESTAMP IS NULL;