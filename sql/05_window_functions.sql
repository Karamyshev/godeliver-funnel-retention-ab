SELECT
    city,
    acquisition_channel,
    total_users,
    paid_users,
    conversion_pct,
    RANK() OVER (
        PARTITION BY city
        ORDER BY conversion_pct DESC
    ) AS channel_rank
FROM (
    SELECT
        city,
        acquisition_channel,
        COUNT(*) AS total_users,
        SUM(has_first_payment) AS paid_users,
        ROUND(
            SUM(has_first_payment) * 100.0 / COUNT(*), 1
        ) AS conversion_pct
    FROM mart_funnel
    WHERE acquisition_channel != 'unknown'
    GROUP BY city, acquisition_channel
) sub
ORDER BY city, channel_rank
