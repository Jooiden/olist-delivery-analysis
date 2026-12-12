-- Olist Delivery Analysis | PostgreSQL
-- Create source tables and load the nine CSV files.

-- Run once in a new, empty database. CSV paths refer to the PostgreSQL server.
-- Change C:/olist_data/ to your actual dataset directory.
-- Alternatively import CSVs using DBeaver into the created tables.
BEGIN;

CREATE TABLE public.olist_customers (
    customer_id character varying(50),
    customer_unique_id character varying(50),
    customer_zip_code_prefix integer,
    customer_city character varying(50),
    customer_state character varying(50)
);

CREATE TABLE public.olist_geolocation (
    geolocation_zip_code_prefix integer,
    geolocation_lat real,
    geolocation_lng real,
    geolocation_city character varying(50),
    geolocation_state character varying(50)
);

CREATE TABLE public.olist_order_items (
    order_id character varying(50),
    order_item_id integer,
    product_id character varying(50),
    seller_id character varying(50),
    shipping_limit_date character varying(50),
    price real,
    freight_value real
);

CREATE TABLE public.olist_order_payments (
    order_id character varying(50),
    payment_sequential integer,
    payment_type character varying(50),
    payment_installments integer,
    payment_value real
);

CREATE TABLE public.olist_order_reviews (
    review_id character varying(50),
    order_id character varying(50),
    review_score integer,
    review_comment_title text,
    review_comment_message text,
    review_creation_date character varying(50),
    review_answer_timestamp character varying(50)
);

CREATE TABLE public.olist_orders (
    order_id character varying(50),
    customer_id character varying(50),
    order_status character varying(50),
    order_purchase_timestamp character varying(50),
    order_approved_at character varying(50),
    order_delivered_carrier_date character varying(50),
    order_delivered_customer_date character varying(50),
    order_estimated_delivery_date character varying(50)
);

CREATE TABLE public.olist_products (
    product_id character varying(50),
    product_category_name character varying(50),
    product_name_lenght integer,
    product_description_lenght integer,
    product_photos_qty integer,
    product_weight_g integer,
    product_length_cm integer,
    product_height_cm integer,
    product_width_cm integer
);

CREATE TABLE public.olist_sellers (
    seller_id character varying(50),
    seller_zip_code_prefix integer,
    seller_city character varying(50),
    seller_state character varying(50)
);

CREATE TABLE public.product_category_name_translation (
    product_category_name character varying(50),
    product_category_name_english character varying(50)
);

COPY public.olist_customers
FROM 'C:/olist_data/olist_customers_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_geolocation
FROM 'C:/olist_data/olist_geolocation_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_order_items
FROM 'C:/olist_data/olist_order_items_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_order_payments
FROM 'C:/olist_data/olist_order_payments_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_order_reviews
FROM 'C:/olist_data/olist_order_reviews_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_orders
FROM 'C:/olist_data/olist_orders_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_products
FROM 'C:/olist_data/olist_products_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.olist_sellers
FROM 'C:/olist_data/olist_sellers_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COPY public.product_category_name_translation
FROM 'C:/olist_data/product_category_name_translation.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8', NULL '');

COMMIT;
