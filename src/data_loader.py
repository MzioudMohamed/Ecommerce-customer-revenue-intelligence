
import pandas as pd
from google.cloud import bigquery

PROJECT_ID = "ecommerce-customer-revenue"
DATASET_ID = "analytics"

# Analytical views required for Phase 5
ANALYTICS_VIEWS = {
    "order_revenue": "vw_order_revenue",
    "monthly_sales": "vw_monthly_sales",
    "monthly_sales_trend": "vw_monthly_sales_trend",
    "customer_performance": "vw_customer_performance",
    "customer_rfm": "vw_customer_rfm",
    "product_performance": "vw_product_performance",
    "category_performance": "vw_category_performance",
    "geographic_performance": "vw_geographic_performance",
    "customer_satisfaction": "vw_customer_satisfaction",
}


def load_analytics_data(client: bigquery.Client) -> dict:
    """
    Load all analytical views from BigQuery into Pandas DataFrames.

    Returns:
        Dictionary containing one DataFrame per analytical view.
    """
    datasets = {}

    for dataset_name, view_name in ANALYTICS_VIEWS.items():

        query = f"""
            SELECT *
            FROM `{PROJECT_ID}.{DATASET_ID}.{view_name}`
        """

        print(f"Loading {view_name}...")

        df = client.query(query).to_dataframe(
            create_bqstorage_client=False
        )

        datasets[dataset_name] = df

        print(f"  Loaded {len(df):,} rows and {len(df.columns)} columns")

    return datasets
