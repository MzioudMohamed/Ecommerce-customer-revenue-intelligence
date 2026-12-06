
-- ============================================================
-- BIGQUERY ANALYTICS LAYER
-- Project: E-commerce Customer & Revenue Intelligence
-- ============================================================


-- 1. ORDER REVENUE
-- One row per order.
-- Aggregate items and payments separately to avoid fanout.

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_order_revenue` AS

WITH item_totals AS (
  SELECT
    order_id,
    SUM(price) AS product_revenue,
    SUM(freight_value) AS freight_revenue,
    SUM(price + freight_value) AS total_order_value,
    COUNT(*) AS total_items
  FROM `ecommerce-customer-revenue.staging.order_items`
  GROUP BY order_id
),

payment_totals AS (
  SELECT
    order_id,
    SUM(payment_value) AS payment_total
  FROM `ecommerce-customer-revenue.staging.order_payments`
  GROUP BY order_id
)

SELECT
  o.order_id,
  o.customer_id,
  o.order_status,
  o.order_purchase_timestamp,
  o.order_delivered_customer_date,

  COALESCE(i.product_revenue, 0) AS product_revenue,
  COALESCE(i.freight_revenue, 0) AS freight_revenue,
  COALESCE(i.total_order_value, 0) AS total_order_value,
  COALESCE(i.total_items, 0) AS total_items,

  COALESCE(p.payment_total, 0) AS payment_total

FROM `ecommerce-customer-revenue.staging.orders` o
LEFT JOIN item_totals i
  ON o.order_id = i.order_id
LEFT JOIN payment_totals p
  ON o.order_id = p.order_id;


-- 2. MONTHLY SALES

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_monthly_sales` AS

SELECT
  DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS sales_month,
  COUNT(*) AS total_orders,
  SUM(product_revenue) AS product_revenue,
  SUM(freight_revenue) AS freight_revenue,
  SUM(total_order_value) AS total_revenue,
  AVG(total_order_value) AS average_order_value

FROM `ecommerce-customer-revenue.analytics.vw_order_revenue`

WHERE order_status = 'delivered'

GROUP BY sales_month;


-- 3. MONTHLY SALES TREND

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_monthly_sales_trend` AS

SELECT
  sales_month,
  total_orders,
  total_revenue,

  LAG(total_revenue) OVER (
    ORDER BY sales_month
  ) AS previous_month_revenue,

  SAFE_DIVIDE(
    total_revenue - LAG(total_revenue) OVER (
      ORDER BY sales_month
    ),
    LAG(total_revenue) OVER (
      ORDER BY sales_month
    )
  ) * 100 AS revenue_growth_pct

FROM `ecommerce-customer-revenue.analytics.vw_monthly_sales`;


-- 4. CUSTOMER PERFORMANCE

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_customer_performance` AS

SELECT
  c.customer_unique_id,

  COUNT(DISTINCT o.order_id) AS total_orders,
  SUM(o.product_revenue) AS total_revenue,
  AVG(o.total_order_value) AS average_order_value,

  MIN(o.order_purchase_timestamp) AS first_purchase_date,
  MAX(o.order_purchase_timestamp) AS last_purchase_date

FROM `ecommerce-customer-revenue.analytics.vw_order_revenue` o

INNER JOIN `ecommerce-customer-revenue.staging.customers` c
  ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_unique_id;


-- 5. CUSTOMER RFM

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_customer_rfm` AS

WITH reference_date AS (
  SELECT
    DATE_ADD(
      DATE(MAX(order_purchase_timestamp)),
      INTERVAL 1 DAY
    ) AS analysis_date
  FROM `ecommerce-customer-revenue.analytics.vw_order_revenue`
  WHERE order_status = 'delivered'
)

SELECT
  c.customer_unique_id,

  DATE_DIFF(
    r.analysis_date,
    DATE(c.last_purchase_date),
    DAY
  ) AS recency,

  c.total_orders AS frequency,
  c.total_revenue AS monetary

FROM `ecommerce-customer-revenue.analytics.vw_customer_performance` c
CROSS JOIN reference_date r;


-- 6. PRODUCT PERFORMANCE

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_product_performance` AS

SELECT
  p.product_id,
  p.product_category_name,
  t.product_category_name_english,

  COUNT(*) AS units_sold,
  COUNT(DISTINCT oi.order_id) AS total_orders,

  SUM(oi.price) AS product_revenue,
  AVG(oi.price) AS average_selling_price

FROM `ecommerce-customer-revenue.staging.order_items` oi

INNER JOIN `ecommerce-customer-revenue.staging.orders` o
  ON oi.order_id = o.order_id

INNER JOIN `ecommerce-customer-revenue.staging.products` p
  ON oi.product_id = p.product_id

LEFT JOIN `ecommerce-customer-revenue.staging.category_translation` t
  ON p.product_category_name = t.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
  p.product_id,
  p.product_category_name,
  t.product_category_name_english;


-- 7. CATEGORY PERFORMANCE

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_category_performance` AS

SELECT
  p.product_category_name,
  t.product_category_name_english,

  COUNT(*) AS units_sold,
  COUNT(DISTINCT oi.order_id) AS total_orders,

  SUM(oi.price) AS category_revenue,
  AVG(oi.price) AS average_selling_price

FROM `ecommerce-customer-revenue.staging.order_items` oi

INNER JOIN `ecommerce-customer-revenue.staging.orders` o
  ON oi.order_id = o.order_id

INNER JOIN `ecommerce-customer-revenue.staging.products` p
  ON oi.product_id = p.product_id

LEFT JOIN `ecommerce-customer-revenue.staging.category_translation` t
  ON p.product_category_name = t.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
  p.product_category_name,
  t.product_category_name_english;


-- 8. GEOGRAPHIC PERFORMANCE

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_geographic_performance` AS

SELECT
  c.customer_state,

  COUNT(DISTINCT o.order_id) AS total_orders,
  COUNT(DISTINCT c.customer_unique_id) AS total_customers,

  SUM(o.product_revenue) AS product_revenue,
  SUM(o.total_order_value) AS total_revenue,

  AVG(o.total_order_value) AS average_order_value

FROM `ecommerce-customer-revenue.analytics.vw_order_revenue` o

INNER JOIN `ecommerce-customer-revenue.staging.customers` c
  ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state;


-- 9. CUSTOMER SATISFACTION

CREATE OR REPLACE VIEW
  `ecommerce-customer-revenue.analytics.vw_customer_satisfaction` AS

WITH review_metrics AS (
  SELECT
    order_id,
    AVG(review_score) AS average_review_score,
    COUNT(*) AS total_reviews,

    COUNTIF(review_score = 5) AS five_star_reviews,
    COUNTIF(review_score = 1) AS one_star_reviews

  FROM `ecommerce-customer-revenue.staging.order_reviews`
  GROUP BY order_id
)

SELECT
  o.order_id,
  o.order_status,

  r.average_review_score,
  COALESCE(r.total_reviews, 0) AS total_reviews,
  COALESCE(r.five_star_reviews, 0) AS five_star_reviews,
  COALESCE(r.one_star_reviews, 0) AS one_star_reviews

FROM `ecommerce-customer-revenue.staging.orders` o

LEFT JOIN review_metrics r
  ON o.order_id = r.order_id;
