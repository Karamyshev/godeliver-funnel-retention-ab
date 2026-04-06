SELECT
    platform,
    COUNT(*)                                            AS total_users,
    SUM(has_first_search)                               AS searched,
    SUM(has_first_order)                                AS ordered,
    SUM(has_first_completed)                            AS completed,
    SUM(has_first_payment)                              AS paid,
    ROUND(SUM(has_first_order) * 100.0 / COUNT(*), 1)  AS order_rate_pct,
    ROUND(SUM(has_first_payment) * 100.0 / COUNT(*), 1) AS payment_rate_pct
FROM mart_funnel
GROUP BY platform
ORDER BY payment_rate_pct DESC



SELECT
    acquisition_channel,
    COUNT(*)                                                AS total_users,
    SUM(has_first_order)                                    AS ordered,
    SUM(has_first_payment)                                  AS paid,
    ROUND(SUM(has_first_order) * 100.0 / COUNT(*), 1)      AS order_rate_pct,
    ROUND(SUM(has_first_payment) * 100.0 / COUNT(*), 1)    AS full_funnel_pct
FROM mart_funnel
WHERE acquisition_channel != 'unknown'
GROUP BY acquisition_channel
ORDER BY full_funnel_pct DESC
