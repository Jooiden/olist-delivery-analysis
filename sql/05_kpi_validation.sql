-- Olist Delivery Analysis | PostgreSQL
-- Validate Power BI KPI cards using the same date and state filters.

-- All states: expected 94,205 orders, 6,531 late, 6.93% late, 4.15 rating.
SELECT
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(is_late) * 100, 2) AS late_pct,
    ROUND((1 - AVG(is_late)) * 100, 2) AS on_time_pct,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(expected_delivery_days), 2) AS avg_expected_days,
    ROUND(AVG(expected_delivery_days - delivery_days), 2)
        AS avg_days_ahead,
    ROUND(AVG(delay_days) FILTER (WHERE is_late = 1), 2)
        AS avg_delay,
    ROUND(AVG(review_score), 2) AS avg_rating,
    COUNT(review_score) AS reviewed_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS negative_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (4, 5))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS positive_pct
FROM public.delivery_analysis
WHERE delivery_month >= '2017-02-01'
  AND delivery_month < '2018-09-01';

-- SP: expected 39,804 orders, 4.56% late, 8.32 days average delay.
SELECT
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(is_late) * 100, 2) AS late_pct,
    ROUND((1 - AVG(is_late)) * 100, 2) AS on_time_pct,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(expected_delivery_days), 2) AS avg_expected_days,
    ROUND(AVG(expected_delivery_days - delivery_days), 2)
        AS avg_days_ahead,
    ROUND(AVG(delay_days) FILTER (WHERE is_late = 1), 2)
        AS avg_delay,
    ROUND(AVG(review_score), 2) AS avg_rating,
    COUNT(review_score) AS reviewed_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS negative_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (4, 5))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS positive_pct
FROM public.delivery_analysis
WHERE delivery_month >= '2017-02-01'
  AND delivery_month < '2018-09-01'
  AND customer_state = 'SP';

-- January to June 2018: expected 39,144 orders, 9.65% late, 10.50 days average delay.
SELECT
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(is_late) * 100, 2) AS late_pct,
    ROUND((1 - AVG(is_late)) * 100, 2) AS on_time_pct,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(expected_delivery_days), 2) AS avg_expected_days,
    ROUND(AVG(expected_delivery_days - delivery_days), 2)
        AS avg_days_ahead,
    ROUND(AVG(delay_days) FILTER (WHERE is_late = 1), 2)
        AS avg_delay,
    ROUND(AVG(review_score), 2) AS avg_rating,
    COUNT(review_score) AS reviewed_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS negative_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (4, 5))
        / NULLIF(COUNT(review_score), 0), 2
    ) AS positive_pct
FROM public.delivery_analysis
WHERE delivery_month >= '2018-01-01'
  AND delivery_month < '2018-07-01';
