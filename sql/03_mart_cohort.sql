WITH user_activity AS (
    SELECT DISTINCT
        u.user_id,
        DATE_TRUNC('month', u.signup_date::DATE)  AS cohort_month,
        DATE_TRUNC('month', e.event_date::DATE)   AS activity_month
    FROM users u
    INNER JOIN events e ON u.user_id = e.user_id
    WHERE e.event_name = 'app_open'
),
cohort_sizes AS (
    SELECT
        DATE_TRUNC('month', signup_date::DATE) AS cohort_month,
        COUNT(DISTINCT user_id)                 AS cohort_size
    FROM users
    GROUP BY 1
),
retention_raw AS (
    SELECT
        a.cohort_month,
        DATE_DIFF('month', a.cohort_month, a.activity_month) AS period_number,
        COUNT(DISTINCT a.user_id) AS active_users
    FROM user_activity a
    GROUP BY 1, 2
)
SELECT
    r.cohort_month,
    cs.cohort_size,
    r.period_number,
    r.active_users,
    ROUND(r.active_users * 100.0 / cs.cohort_size, 1) AS retention_pct
FROM retention_raw r
JOIN cohort_sizes cs ON r.cohort_month = cs.cohort_month
WHERE r.period_number >= 0
ORDER BY r.cohort_month, r.period_number
