-- Olist Delivery Analysis | PostgreSQL
-- Inspect source data before building the analytical table.

-- Source row counts.
SELECT 'customers' AS table_name, COUNT(*) AS rows_count FROM olist_customers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM olist_geolocation
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist_order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM olist_order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM olist_order_reviews
UNION ALL
SELECT 'orders', COUNT(*) FROM olist_orders
UNION ALL
SELECT 'products', COUNT(*) FROM olist_products
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist_sellers
UNION ALL
SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;

-- Order status distribution.
SELECT
    order_status,
    COUNT(*) AS orders_count
FROM public.olist_orders
GROUP BY order_status
ORDER BY orders_count DESC;

-- Missing delivery dates.
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
          AND order_delivered_customer_date IS NULL
    ) AS missing_actual_date,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
          AND order_estimated_delivery_date IS NULL
    ) AS missing_estimated_date
FROM public.olist_orders;

-- Duplicate order IDs.
SELECT
    order_id,
    COUNT(*) AS duplicates_count
FROM public.olist_orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicates_count DESC;

-- Customer ID uniqueness and missing states.
SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(*) FILTER (
        WHERE customer_state IS NULL
    ) AS missing_states
FROM public.olist_customers;

-- Review coverage and score range.
SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT order_id) AS reviewed_orders,
    COUNT(*) FILTER (
        WHERE review_score IS NULL
    ) AS missing_scores,
    MIN(review_score) AS min_score,
    MAX(review_score) AS max_score
FROM public.olist_order_reviews;

-- Baseline late delivery rate.
WITH delivery_data AS (
    SELECT
        order_id,
        order_estimated_delivery_date::date AS estimated_date,
        order_delivered_customer_date::date AS actual_date
    FROM public.olist_orders
    WHERE order_status = 'delivered'
      AND order_estimated_delivery_date IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(*) AS total_deliveries,
    COUNT(*) FILTER (
        WHERE actual_date > estimated_date
    ) AS late_deliveries,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE actual_date > estimated_date
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS late_percentage
FROM delivery_data;
