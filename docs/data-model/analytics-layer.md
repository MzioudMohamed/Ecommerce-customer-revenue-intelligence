
# Analytics Layer

## Objective

Provide business-ready SQL views for reporting and analysis.

## Views

| View | Purpose | Grain |
|---|---|---|
| vw_order_revenue | Order revenue and payments | One row per order |
| vw_monthly_sales | Monthly sales KPIs | One row per month |
| vw_monthly_sales_trend | Monthly revenue growth | One row per month |
| vw_customer_performance | Customer purchasing behavior | One row per customer |
| vw_customer_rfm | RFM metrics | One row per customer |
| vw_product_performance | Product performance | One row per product |
| vw_category_performance | Category performance | One row per category |
| vw_geographic_performance | Sales by customer state | One row per state |
| vw_customer_satisfaction | Customer review indicators | One row per order |

## Business Rules

- Only delivered orders are included in realized sales.
- Product revenue excludes freight.
- Total order value includes product revenue and freight.
- Payment totals are calculated separately.
- RFM uses customer_unique_id.
- RFM monetary value represents product revenue.
- RFM reference date is the day after the latest delivered purchase.
- Missing product categories are classified as Unknown.
- Review records are retained without deduplication.

## Technical Notes

- Source tables: clean schema.
- Analytical views: analytics schema.
- PostgreSQL is the initial analytical database.
- The views will support subsequent BI reporting.
