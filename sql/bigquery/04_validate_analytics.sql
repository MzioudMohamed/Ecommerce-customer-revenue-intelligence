-- 1. Vérifier le nombre de commandes
SELECT
  (SELECT COUNT(*)
   FROM `ecommerce-customer-revenue.staging.orders`) AS staging_orders,

  (SELECT COUNT(*)
   FROM `ecommerce-customer-revenue.analytics.vw_order_revenue`) AS analytics_orders,

  (SELECT COUNT(DISTINCT order_id)
   FROM `ecommerce-customer-revenue.analytics.vw_order_revenue`) AS distinct_analytics_orders;


-- 2. Réconcilier le chiffre d'affaires des commandes livrées
SELECT
  SUM(total_order_value) AS revenue_from_orders,
  (SELECT SUM(total_revenue)
   FROM `ecommerce-customer-revenue.analytics.vw_monthly_sales`) AS revenue_from_monthly_sales
FROM `ecommerce-customer-revenue.analytics.vw_order_revenue`
WHERE order_status = 'delivered';


-- 3. Vérifier les principales vues analytiques
SELECT
  'customer_performance' AS view_name,
  COUNT(*) AS total_rows
FROM `ecommerce-customer-revenue.analytics.vw_customer_performance`

UNION ALL

SELECT
  'customer_rfm',
  COUNT(*)
FROM `ecommerce-customer-revenue.analytics.vw_customer_rfm`

UNION ALL

SELECT
  'product_performance',
  COUNT(*)
FROM `ecommerce-customer-revenue.analytics.vw_product_performance`

UNION ALL

SELECT
  'category_performance',
  COUNT(*)
FROM `ecommerce-customer-revenue.analytics.vw_category_performance`

UNION ALL

SELECT
  'geographic_performance',
  COUNT(*)
FROM `ecommerce-customer-revenue.analytics.vw_geographic_performance`

UNION ALL

SELECT
  'customer_satisfaction',
  COUNT(*)
FROM `ecommerce-customer-revenue.analytics.vw_customer_satisfaction`

ORDER BY view_name;