import pandas as pd
import sqlite3

files = {
    "olist_customers_dataset.csv": "customers",
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "olist_geolocation_dataset.csv": "geolocation",
    "product_category_name_translation.csv": "category_translation",
}

conn = sqlite3.connect("data/olist.db")
for file, table in files.items():
    df = pd.read_csv(f"data/{file}")
    df.to_sql(table, conn, if_exists="replace", index=False)
    print(f"{table}: {len(df)} rows loaded")
conn.close()