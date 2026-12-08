# E-Commerce Analytics Project

## Business Question
Why is revenue growth slowing, which customers and products drive profit,
and what should the company do about it?

## Dataset
[Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle.
Download the CSVs and place them in a `data/` folder.

## Data Dictionary
| Table | One row = | Key columns |
|---|---|---|
| customers | one customer record per order | customer_id, customer_unique_id, city, state |
| orders | one order | order_id, customer_id, order_status, timestamps |
| order_items | one product line in an order | order_id, product_id, seller_id, price, freight_value |
| order_payments | one payment | order_id, payment_type, payment_value |
| order_reviews | one review | order_id, review_score |
| products | one product | product_id, category |
| sellers | one seller | seller_id, city, state |
| geolocation | one zip code coordinate | zip_code_prefix, lat, lng |
| category_translation | one category | Portuguese and English names |

## Data Notes and Traps
- customer_id changes per order; use customer_unique_id for repeat customers
- Orders can have multiple items and multiple payments (watch for row duplication in joins)
- Some orders are canceled or undelivered
- Categories need translation to English
