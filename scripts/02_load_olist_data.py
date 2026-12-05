
import os
from pathlib import Path

import psycopg2
from dotenv import load_dotenv

# Load environment variables
PROJECT_ROOT = Path(__file__).resolve().parents[1]
load_dotenv(PROJECT_ROOT / ".env")

DATA_PATH = PROJECT_ROOT / "data" / "raw"

# CSV to PostgreSQL table mapping
TABLES = {
    "customers": "olist_customers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}


def load_data():
    connection = psycopg2.connect(
        host=os.getenv("POSTGRES_HOST", "localhost"),
        port=os.getenv("POSTGRES_PORT", "5432"),
        database=os.getenv("POSTGRES_DB"),
        user=os.getenv("POSTGRES_USER"),
        password=os.getenv("POSTGRES_PASSWORD"),
    )

    try:
        with connection:
            with connection.cursor() as cursor:

                for table, filename in TABLES.items():
                    file_path = DATA_PATH / filename

                    if not file_path.exists():
                        raise FileNotFoundError(file_path)

                    print(f"Loading {filename}...")

                    cursor.execute(
                        f"TRUNCATE TABLE staging.{table}"
                    )

                    with open(file_path, "r", encoding="utf-8-sig") as csv_file:
                        cursor.copy_expert(
                            f"""
                            COPY staging.{table}
                            FROM STDIN
                            WITH (
                                FORMAT CSV,
                                HEADER TRUE,
                                ENCODING 'UTF8'
                            )
                            """,
                            csv_file,
                        )

                    print(f"Loaded {cursor.rowcount:,} rows into staging.{table}")

        print("\nAll tables loaded successfully.")

    finally:
        connection.close()


if __name__ == "__main__":
    load_data()
