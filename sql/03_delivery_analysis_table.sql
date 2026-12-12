-- Olist Delivery Analysis | PostgreSQL
-- Build the analytical table. Run once after source checks.

BEGIN;

-- Keep delivered orders with valid dates and the latest review per order. delivery_month is based on the estimated delivery date. Keep Russian delay labels for Power BI.
CREATE TABLE public.delivery_analysis AS
WITH latest_reviews AS (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC NULLS LAST,
                     review_id DESC
        ) AS rn
    FROM public.olist_order_reviews
),
delivery_data AS (
    SELECT
        o.order_id,
        c.customer_state,
        o.order_estimated_delivery_date::date
            AS estimated_date,
        o.order_delivered_customer_date::date
            AS actual_date,
        DATE_TRUNC(
    'month',
    o.order_estimated_delivery_date::timestamp
)::date AS delivery_month,
        GREATEST(
            o.order_delivered_customer_date::date
            - o.order_estimated_delivery_date::date,
            0
        ) AS delay_days,
        r.review_score
    FROM public.olist_orders o
    JOIN public.olist_customers c
        ON o.customer_id = c.customer_id
    LEFT JOIN latest_reviews r
        ON o.order_id = r.order_id
        AND r.rn = 1
    WHERE o.order_status = 'delivered'
      AND o.order_estimated_delivery_date IS NOT NULL
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    *,
    CASE
        WHEN delay_days > 0 THEN 1
        ELSE 0
    END AS is_late,
    CASE
        WHEN delay_days = 0 THEN 'Вовремя или раньше'
        WHEN delay_days BETWEEN 1 AND 3 THEN '1–3 дня'
        WHEN delay_days BETWEEN 4 AND 7 THEN '4–7 дней'
        ELSE '8+ дней'
    END AS delay_group
FROM delivery_data;

-- Add delivery duration fields.
ALTER TABLE public.delivery_analysis
ADD COLUMN purchase_date DATE,
ADD COLUMN delivery_days INTEGER,
ADD COLUMN expected_delivery_days INTEGER;

UPDATE public.delivery_analysis AS d
SET
    purchase_date = o.order_purchase_timestamp::date,
    delivery_days = d.actual_date
        - o.order_purchase_timestamp::date,
    expected_delivery_days = d.estimated_date
        - o.order_purchase_timestamp::date
FROM public.olist_orders AS o
WHERE d.order_id = o.order_id;

COMMIT;

-- Validate analytical grain and review coverage.
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(is_late) * 100, 2) AS late_percentage,
    COUNT(review_score) AS orders_with_reviews
FROM public.delivery_analysis;

-- Check purchase dates and negative durations.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT d.order_id) AS unique_orders,
    COUNT(*) FILTER (
        WHERE o.order_purchase_timestamp IS NULL
    ) AS missing_purchase_dates,
    COUNT(*) FILTER (
        WHERE d.actual_date < o.order_purchase_timestamp::date
    ) AS negative_delivery_days,
    COUNT(*) FILTER (
        WHERE d.estimated_date < o.order_purchase_timestamp::date
    ) AS negative_expected_days,
    ROUND(AVG(
        d.actual_date - o.order_purchase_timestamp::date
    ), 2) AS avg_delivery_days,
    ROUND(AVG(
        d.estimated_date - o.order_purchase_timestamp::date
    ), 2) AS avg_expected_days
FROM public.delivery_analysis AS d
LEFT JOIN public.olist_orders AS o
    ON d.order_id = o.order_id;

SELECT
    COUNT(*) AS total_orders,
    COUNT(purchase_date) AS filled_purchase_dates,
    COUNT(delivery_days) AS filled_delivery_days,
    COUNT(expected_delivery_days) AS filled_expected_days,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(expected_delivery_days), 2) AS avg_expected_days
FROM public.delivery_analysis;
