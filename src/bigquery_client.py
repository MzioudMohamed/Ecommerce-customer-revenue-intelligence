
from google.cloud import bigquery

PROJECT_ID = "ecommerce-customer-revenue"
LOCATION = "europe-west1"

def get_bigquery_client():
    """
    Initialize and return a BigQuery client.
    Authentication uses Application Default Credentials.
    """
    client = bigquery.Client(
        project=PROJECT_ID,
        location=LOCATION
    )

    return client
