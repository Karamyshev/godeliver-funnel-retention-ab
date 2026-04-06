WITH ab_users AS (
    SELECT *
    FROM users
    WHERE experiment_id = 'onboarding_v2_jan24'
),
user_funnel AS (
    SELECT
        user_id,
        MAX(CASE WHEN event_name = 'first_search'     THEN 1 ELSE 0 END) AS has_first_search,
        MAX(CASE WHEN event_name = 'first_order'      THEN 1 ELSE 0 END) AS has_first_order,
        MAX(CASE WHEN event_name = 'first_completed'  THEN 1 ELSE 0 END) AS has_first_completed,
        MAX(CASE WHEN event_name = 'first_payment'    THEN 1 ELSE 0 END) AS has_first_payment,
        MAX(CASE WHEN event_name = 'second_completed' THEN 1 ELSE 0 END) AS has_second_completed
    FROM events
    WHERE event_name IN (
        'first_search', 'first_order', 'first_completed',
        'first_payment', 'second_completed'
    )
    GROUP BY user_id
),
user_revenue AS (
    SELECT
        p.user_id,
        SUM(CASE
            WHEN p.payment_status = 'success'
            THEN p.payment_amount ELSE 0
        END) AS total_revenue
    FROM payments p
    INNER JOIN ab_users a ON p.user_id = a.user_id
    GROUP BY p.user_id
)
SELECT
    a.user_id,
    a.ab_group,
    a.platform,
    a.acquisition_channel,
    a.age_group,
    a.city,
    COALESCE(f.has_first_search, 0)     AS has_first_search,
    COALESCE(f.has_first_order, 0)      AS has_first_order,
    COALESCE(f.has_first_completed, 0)  AS has_first_completed,
    COALESCE(f.has_first_payment, 0)    AS has_first_payment,
    COALESCE(f.has_second_completed, 0) AS has_second_completed,
    COALESCE(r.total_revenue, 0)        AS total_revenue
FROM ab_users a
LEFT JOIN user_funnel f ON a.user_id = f.user_id
LEFT JOIN user_revenue r ON a.user_id = r.user_id
