
-- ============================================================
-- ANALYTICS VALIDATION
-- ============================================================

-- 1. Verify that all views exist
SELECT
    table_name
FROM information_schema.views
WHERE table_schema = 'analytics'
ORDER BY table_name;


-- 2. Order revenue overview
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,

    SUM(total_order_value) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_revenue,

    AVG(total_order_value) FILTER (
        WHERE order_status = 'delivered'
    ) AS average_order_value

FROM analytics.vw_order_revenue;


-- 3. Compare item revenue and payment totals
SELECT
    SUM(product_revenue) AS product_revenue,
    SUM(freight_revenue) AS freight_revenue,
    SUM(total_order_value) AS order_value,
    SUM(payment_total) AS payment_total,

    SUM(total_order_value) - SUM(payment_total)
        AS reconciliation_difference

FROM analytics.vw_order_revenue
WHERE order_status = 'delivered';


-- 4. Monthly sales
SELECT *
FROM analytics.vw_monthly_sales
ORDER BY sales_month;


-- 5. Customer performance
SELECT
    COUNT(*) AS total_customers,
    SUM(total_orders) AS total_delivered_orders,
    AVG(total_orders) AS average_orders_per_customer,
    SUM(total_revenue) AS total_customer_revenue
FROM analytics.vw_customer_performance;


-- 6. RFM overview
SELECT
    COUNT(*) AS customers,
    AVG(recency_days) AS average_recency,
    AVG(frequency) AS average_frequency,
    AVG(monetary) AS average_monetary
FROM analytics.vw_customer_rfm;


-- 7. Top 10 products
SELECT *
FROM analytics.vw_product_performance
ORDER BY product_revenue DESC
LIMIT 10;


-- 8. Category performance
SELECT *
FROM analytics.vw_category_performance
ORDER BY product_revenue DESC;


-- 9. Geographic performance
SELECT *
FROM analytics.vw_geographic_performance
ORDER BY total_revenue DESC;


-- 10. Customer satisfaction
SELECT
    COUNT(*) AS total_orders_with_customer_records,
    AVG(average_review_score) AS average_review_score,
    SUM(review_records) AS total_review_records
FROM analytics.vw_customer_satisfaction;
