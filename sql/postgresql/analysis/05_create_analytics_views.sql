
-- ============================================================
-- PROJECT: E-commerce Customer & Revenue Intelligence
-- DATABASE: Olist
-- PHASE 3: ANALYTICS LAYER
-- FILE: 04_create_analytics_views.sql
-- ============================================================

CREATE SCHEMA IF NOT EXISTS analytics;


-- ============================================================
-- 1. ORDER REVENUE
-- Grain: one row per order
-- Revenue: item price + freight
-- Payments are aggregated separately to avoid fanout.
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_order_revenue AS

WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS total_items,
        SUM(price) AS product_revenue,
        SUM(freight_value) AS freight_revenue,
        SUM(price + freight_value) AS total_order_value
    FROM clean.order_items
    GROUP BY order_id
),

payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM clean.order_payments
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_purchase_timestamp::DATE AS order_date,

    COALESCE(i.total_items, 0) AS total_items,
    COALESCE(i.product_revenue, 0) AS product_revenue,
    COALESCE(i.freight_revenue, 0) AS freight_revenue,
    COALESCE(i.total_order_value, 0) AS total_order_value,

    COALESCE(p.payment_total, 0) AS payment_total

FROM clean.orders o
LEFT JOIN item_totals i
    ON o.order_id = i.order_id
LEFT JOIN payment_totals p
    ON o.order_id = p.order_id;


-- ============================================================
-- 2. MONTHLY SALES
-- Only delivered orders are considered realized sales.
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_monthly_sales AS

SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::DATE
        AS sales_month,

    COUNT(*) AS total_orders,
    SUM(total_items) AS total_items,
    SUM(product_revenue) AS product_revenue,
    SUM(freight_revenue) AS freight_revenue,
    SUM(total_order_value) AS total_revenue,
    AVG(total_order_value) AS average_order_value

FROM analytics.vw_order_revenue

WHERE order_status = 'delivered'

GROUP BY DATE_TRUNC('month', order_purchase_timestamp);



-- ============================================================
-- 2B. MONTHLY SALES GROWTH
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_monthly_sales_trend AS

WITH monthly AS (
    SELECT *
    FROM analytics.vw_monthly_sales
),

previous_month AS (
    SELECT
        *,
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly
)

SELECT
    sales_month,
    total_orders,
    total_items,
    product_revenue,
    freight_revenue,
    total_revenue,
    average_order_value,
    previous_month_revenue,

    ROUND(
        100.0 * (
            total_revenue - previous_month_revenue
        ) / NULLIF(previous_month_revenue, 0),
        2
    ) AS revenue_growth_percentage

FROM previous_month;

-- ============================================================
-- 3. CUSTOMER PERFORMANCE
-- Grain: one row per customer_unique_id
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_customer_performance AS

SELECT
    c.customer_unique_id,

    COUNT(DISTINCT r.order_id) AS total_orders,

    SUM(r.product_revenue) AS product_revenue,
    SUM(r.total_order_value) AS total_revenue,

    AVG(r.total_order_value) AS average_order_value,

    MIN(r.order_purchase_timestamp) AS first_purchase_date,
    MAX(r.order_purchase_timestamp) AS last_purchase_date

FROM clean.customers c

INNER JOIN analytics.vw_order_revenue r
    ON c.customer_id = r.customer_id

WHERE r.order_status = 'delivered'

GROUP BY c.customer_unique_id;


-- ============================================================
-- 4. CUSTOMER RFM
-- Recency: days since last purchase
-- Frequency: number of delivered orders
-- Monetary: product revenue, excluding freight
-- Reference date: day after the latest delivered purchase
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_customer_rfm AS

WITH reference_date AS (
    SELECT
        MAX(order_purchase_timestamp)::DATE + 1 AS reference_date
    FROM analytics.vw_order_revenue
    WHERE order_status = 'delivered'
),

customer_metrics AS (
    SELECT
        c.customer_unique_id,

        MAX(r.order_purchase_timestamp)::DATE
            AS last_purchase_date,

        COUNT(DISTINCT r.order_id) AS frequency,

        SUM(r.product_revenue) AS monetary

    FROM clean.customers c

    INNER JOIN analytics.vw_order_revenue r
        ON c.customer_id = r.customer_id

    WHERE r.order_status = 'delivered'

    GROUP BY c.customer_unique_id
)

SELECT
    cm.customer_unique_id,
    rd.reference_date,
    cm.last_purchase_date,

    rd.reference_date - cm.last_purchase_date AS recency_days,

    cm.frequency,
    cm.monetary

FROM customer_metrics cm
CROSS JOIN reference_date rd;


-- ============================================================
-- 5. PRODUCT PERFORMANCE
-- Grain: one row per product
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_product_performance AS

SELECT
    p.product_id,

    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,

    COUNT(*) AS units_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    SUM(oi.price) AS product_revenue,

    SUM(oi.freight_value) AS freight_revenue,

    AVG(oi.price) AS average_selling_price

FROM clean.order_items oi

INNER JOIN clean.orders o
    ON oi.order_id = o.order_id

INNER JOIN clean.products p
    ON oi.product_id = p.product_id

LEFT JOIN clean.category_translation t
    ON p.product_category_name = t.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    p.product_id,
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    );


-- ============================================================
-- 6. CATEGORY PERFORMANCE
-- Grain: one row per product category
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_category_performance AS

SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,

    COUNT(*) AS units_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    SUM(oi.price) AS product_revenue,

    SUM(oi.freight_value) AS freight_revenue

FROM clean.order_items oi

INNER JOIN clean.orders o
    ON oi.order_id = o.order_id

INNER JOIN clean.products p
    ON oi.product_id = p.product_id

LEFT JOIN clean.category_translation t
    ON p.product_category_name = t.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    );



-- ============================================================
-- 7. GEOGRAPHIC PERFORMANCE
-- Grain: one row per customer state
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_geographic_performance AS

SELECT
    c.customer_state,

    COUNT(DISTINCT r.order_id) AS total_orders,

    COUNT(DISTINCT c.customer_unique_id) AS total_customers,

    SUM(r.product_revenue) AS product_revenue,

    SUM(r.total_order_value) AS total_revenue,

    AVG(r.total_order_value) AS average_order_value

FROM clean.customers c

INNER JOIN analytics.vw_order_revenue r
    ON c.customer_id = r.customer_id

WHERE r.order_status = 'delivered'

GROUP BY c.customer_state;


-- ============================================================
-- 8. CUSTOMER SATISFACTION
-- Review records are retained as provided in staging.
-- Duplicate review_id values are not deduplicated here.
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_customer_satisfaction AS

SELECT
    o.order_id,
    c.customer_unique_id,

    COUNT(r.review_id) AS review_records,

    AVG(r.review_score::NUMERIC) AS average_review_score,

    COUNT(*) FILTER (
        WHERE r.review_score = 5
    ) AS five_star_reviews,

    COUNT(*) FILTER (
        WHERE r.review_score = 1
    ) AS one_star_reviews

FROM clean.orders o

INNER JOIN clean.customers c
    ON o.customer_id = c.customer_id

LEFT JOIN clean.order_reviews r
    ON o.order_id = r.order_id

GROUP BY
    o.order_id,
    c.customer_unique_id;


-- ============================================================
-- END OF ANALYTICS VIEWS
-- ============================================================
