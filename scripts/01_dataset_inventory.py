
from pathlib import Path
import pandas as pd

# Project paths
PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DATA_PATH = PROJECT_ROOT / "data" / "raw"

# Expected source files
CSV_FILES = [
    "olist_customers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "product_category_name_translation.csv",
]


def inspect_csv(file_path: Path):
    """Inspect one CSV without modifying the source file."""

    print("\n" + "=" * 75)
    print(f"FILE: {file_path.name}")
    print("=" * 75)

    # Read the CSV
    df = pd.read_csv(file_path, encoding="utf-8")

    print(f"Rows: {len(df):,}")
    print(f"Columns: {len(df.columns)}")

    print("\nColumn names:")
    print(df.columns.tolist())

    print("\nData types:")
    print(df.dtypes.to_string())

    print("\nMissing values:")
    missing = df.isnull().sum()
    missing = missing[missing > 0]

    if missing.empty:
        print("No missing values detected.")
    else:
        print(missing.to_string())

    print("\nDuplicate rows:")
    print(df.duplicated().sum())

    print("\nFirst 3 rows:")
    print(df.head(3).to_string(index=False))


def main():
    if not RAW_DATA_PATH.exists():
        raise FileNotFoundError(
            f"Raw data directory not found: {RAW_DATA_PATH}"
        )

    print("OLIST DATASET - INITIAL INVENTORY")
    print(f"Data directory: {RAW_DATA_PATH}")

    for filename in CSV_FILES:
        file_path = RAW_DATA_PATH / filename

        if not file_path.exists():
            print(f"\n[MISSING FILE] {filename}")
            continue

        inspect_csv(file_path)


if __name__ == "__main__":
    main()
