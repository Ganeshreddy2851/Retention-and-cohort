WITH cohort AS (
    SELECT player_id, FORMAT(signup_date, 'yyyy-MM') AS cohort_month
    FROM players
),
activity AS (
    SELECT
        b.player_id,
        DATEDIFF(DAY, p.signup_date, b.bet_date) / 7 AS week_number
    FROM bets b
    JOIN players p ON p.player_id = b.player_id
),
weekly_active AS (
    SELECT DISTINCT c.cohort_month, a.player_id, a.week_number
    FROM cohort c
    JOIN activity a ON c.player_id = a.player_id
    WHERE a.week_number BETWEEN 0 AND 12
)
SELECT
    cohort_month,
    week_number,
    COUNT(DISTINCT player_id) AS active_players
FROM weekly_active
GROUP BY cohort_month, week_number
ORDER BY cohort_month, week_number;

WITH cohort AS (
    SELECT player_id, FORMAT(signup_date, 'yyyy-MM') AS cohort_month
    FROM players
),
activity AS (
    SELECT
        b.player_id,
        DATEDIFF(DAY, p.signup_date, b.bet_date) / 7 AS week_number
    FROM bets b
    JOIN players p ON p.player_id = b.player_id
),
week0_cohort AS (
    -- the fixed starting group: players active in their own week 0
    SELECT DISTINCT c.cohort_month, a.player_id
    FROM cohort c
    JOIN activity a ON c.player_id = a.player_id
    WHERE a.week_number = 0
),
weekly_active AS (
    SELECT DISTINCT c.cohort_month, a.player_id, a.week_number
    FROM cohort c
    JOIN activity a ON c.player_id = a.player_id
    WHERE a.week_number BETWEEN 0 AND 12
),
cohort_counts AS (
    -- only count players from weekly_active who were in the week0_cohort
    SELECT wa.cohort_month, wa.week_number, COUNT(DISTINCT wa.player_id) AS active_players
    FROM weekly_active wa
    JOIN week0_cohort w0 ON wa.player_id = w0.player_id AND wa.cohort_month = w0.cohort_month
    GROUP BY wa.cohort_month, wa.week_number
),
week0_size AS (
    SELECT cohort_month, COUNT(DISTINCT player_id) AS week0_players
    FROM week0_cohort
    GROUP BY cohort_month
)
SELECT
    c.cohort_month,
    c.week_number,
    c.active_players,
    w.week0_players,
    ROUND(100.0 * c.active_players / w.week0_players, 1) AS pct_retained
FROM cohort_counts c
JOIN week0_size w ON c.cohort_month = w.cohort_month
ORDER BY c.cohort_month, c.week_number;