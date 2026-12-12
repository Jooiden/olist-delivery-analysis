-- Olist Delivery Analysis | PostgreSQL
-- Explore delivery performance and customer satisfaction across the full analytical table.

-- Delivery performance by state.
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(
        AVG(is_late) * 100,
        2
    ) AS late_percentage
FROM public.delivery_analysis
GROUP BY customer_state
ORDER BY late_orders DESC;

-- Monthly delivery performance.
SELECT
    delivery_month,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(
        AVG(is_late) * 100,
        2
    ) AS late_percentage
FROM public.delivery_analysis
GROUP BY delivery_month
ORDER BY delivery_month;

-- Delivery duration and delay severity.
SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(
        o.order_delivered_customer_date::date
        - o.order_purchase_timestamp::date
    ), 2) AS avg_delivery_days,
    ROUND(AVG(
        CASE
            WHEN d.is_late = 1
            THEN d.delay_days
        END
    ), 2) AS avg_delay_days,
    MAX(d.delay_days) AS max_delay_days
FROM public.delivery_analysis d
JOIN public.olist_orders o
    ON d.order_id = o.order_id;

-- Ten longest delays.
SELECT
    d.order_id,
    d.customer_state,
    o.order_purchase_timestamp,
    d.estimated_date,
    d.actual_date,
    d.delay_days,
    d.review_score
FROM public.delivery_analysis d
JOIN public.olist_orders o
    ON d.order_id = o.order_id
WHERE d.is_late = 1
ORDER BY d.delay_days DESC
LIMIT 10;

-- Sensitivity to extreme delays.
SELECT
    COUNT(*) FILTER (
        WHERE delay_days > 30
    ) AS delays_over_30,
    COUNT(*) FILTER (
        WHERE delay_days > 60
    ) AS delays_over_60,
    COUNT(*) FILTER (
        WHERE delay_days > 90
    ) AS delays_over_90,
    ROUND(
        AVG(delay_days) FILTER (
            WHERE is_late = 1
        ), 2
    ) AS avg_delay_all,
    ROUND(
        AVG(delay_days) FILTER (
            WHERE is_late = 1
              AND delay_days <= 30
        ), 2
    ) AS avg_delay_without_extremes
FROM public.delivery_analysis;

-- Review quality and sentiment distribution.
SELECT
    COUNT(*) AS total_orders,
    COUNT(review_score) AS reviewed_orders,
    COUNT(*) FILTER (
        WHERE review_score IS NULL
    ) AS missing_reviews,
    COUNT(*) FILTER (
        WHERE review_score NOT BETWEEN 1 AND 5
    ) AS invalid_reviews,
    ROUND(AVG(review_score), 2) AS avg_rating,
    COUNT(*) FILTER (
        WHERE review_score IN (1, 2)
    ) AS negative_reviews,
    COUNT(*) FILTER (
        WHERE review_score = 3
    ) AS neutral_reviews,
    COUNT(*) FILTER (
        WHERE review_score IN (4, 5)
    ) AS positive_reviews
FROM public.delivery_analysis;

-- Customer satisfaction by delay group.
SELECT
    delay_group,
    COUNT(*) AS total_orders,
    COUNT(review_score) AS reviewed_orders,
    ROUND(AVG(review_score), 2) AS avg_rating,
    COUNT(*) FILTER (
        WHERE review_score IN (1, 2)
    ) AS negative_reviews,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score IN (1, 2)
        ) / NULLIF(COUNT(review_score), 0),
        2
    ) AS negative_review_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score IN (4, 5)
        ) / NULLIF(COUNT(review_score), 0),
        2
    ) AS positive_review_pct
FROM public.delivery_analysis
GROUP BY delay_group
ORDER BY MIN(delay_days);
