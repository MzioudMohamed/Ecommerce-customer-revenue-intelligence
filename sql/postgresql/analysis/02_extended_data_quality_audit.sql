
-- 1. Doublons dans order_items
SELECT order_id, order_item_id, COUNT(*) AS occurrences
FROM staging.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- 2. Doublons dans les paiements
SELECT order_id, payment_sequential, COUNT(*) AS occurrences
FROM staging.order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- 3. Commandes sans paiement
SELECT COUNT(*) AS orders_without_payment
FROM staging.orders o
LEFT JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE p.order_id IS NULL;

-- 4. Cohérence des montants
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price::NUMERIC + freight_value::NUMERIC) AS item_total
    FROM staging.order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value::NUMERIC) AS payment_total
    FROM staging.order_payments
    GROUP BY order_id
)
SELECT
    i.order_id,
    i.item_total,
    p.payment_total,
    i.item_total - p.payment_total AS difference
FROM item_totals i
JOIN payment_totals p ON i.order_id = p.order_id
WHERE ABS(i.item_total - p.payment_total) > 0.01
ORDER BY ABS(i.item_total - p.payment_total) DESC;

-- 5. Incohérences chronologiques
SELECT COUNT(*) AS invalid_delivery_dates
FROM staging.orders
WHERE order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date::TIMESTAMP
      < order_purchase_timestamp::TIMESTAMP;

-- 6. Doublons dans les avis
SELECT review_id, COUNT(*) AS occurrences
FROM staging.order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;

