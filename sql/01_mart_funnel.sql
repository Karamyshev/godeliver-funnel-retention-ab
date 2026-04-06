WITH user_stages AS (
    SELECT
        user_id,
        MAX(CASE WHEN event_name = 'app_download'    THEN 1 ELSE 0 END) AS has_download,
        MAX(CASE WHEN event_name = 'signup'           THEN 1 ELSE 0 END) AS has_signup,
        MAX(CASE WHEN event_name = 'first_search'     THEN 1 ELSE 0 END) AS has_first_search,
        MAX(CASE WHEN event_name = 'first_order'      THEN 1 ELSE 0 END) AS has_first_order,
        MAX(CASE WHEN event_name = 'first_completed'  THEN 1 ELSE 0 END) AS has_first_completed,
        MAX(CASE WHEN event_name = 'first_payment'    THEN 1 ELSE 0 END) AS has_first_payment,
        MAX(CASE WHEN event_name = 'second_completed' THEN 1 ELSE 0 END) AS has_second_completed
    FROM events
    WHERE event_name IN (
        'app_download', 'signup', 'first_search', 'first_order',
        'first_completed', 'first_payment', 'second_completed'
    )
    GROUP BY user_id
)
SELECT
    u.user_id,
    u.signup_date,
    u.platform,
    u.acquisition_channel,
    u.country,
    u.city,
    u.age_group,
    u.ab_group,
    u.experiment_id,
    COALESCE(s.has_download, 0)         AS has_download,
    COALESCE(s.has_signup, 0)           AS has_signup,
    COALESCE(s.has_first_search, 0)     AS has_first_search,
    COALESCE(s.has_first_order, 0)      AS has_first_order,
    COALESCE(s.has_first_completed, 0)  AS has_first_completed,
    COALESCE(s.has_first_payment, 0)    AS has_first_payment,
    COALESCE(s.has_second_completed, 0) AS has_second_completed
FROM users u
LEFT JOIN user_stages s ON u.user_id = s.user_id
