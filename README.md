# Player Retention & Cohort Analysis — Sports Betting

Cohort retention analysis on a synthetic sportsbook player lifecycle dataset (5,000 players, ~89K bets), identifying which **bonus types** and **acquisition channels** drive long-term player retention.

**Tools:** SQL Server (T-SQL) · Tableau · Python (data generation)


## Business Questions

1. How does player retention decay over the first 12 weeks after signup?
2. Which bonus types (Deposit Match, Free Bet, No Bonus) retain players best?
3. Which acquisition channels bring the highest-quality players?

## Key Findings

| Segment | Week-12 Retention |

| **Bonus:** Deposit Match | 19.1% |
| **Bonus:** Free Bet | 6.7% |
| **Bonus:** No Bonus | 1.0% |
| **Channel:** Referral | 29.1% |
| **Channel:** Organic Search | 17.5% |
| **Channel:** Direct | 9.5% |
| **Channel:** Paid Social | 2.4% |

 **~20x retention gap by bonus type** — bonus investment drives long-term player value, not just acquisition
 **~12x gap by channel** — Paid Social was buying low-intent players; Referral traffic is the highest quality
 **~50% of activated players churn within 2 weeks** — days 3–14 are the critical engagement window

## Recommendations

1. Shift acquisition budget from Paid Social toward referral incentive programs
2. A/B test extending Deposit Match offers to unbonused segments
3. Build an early-lifecycle engagement campaign targeting days 3–14



## Repository Structure

```
├── data/
│   ├── generate_data.py        # Synthetic dataset generator (players, funnel, deposits, bets)
│   ├── players.csv
│   ├── funnel_events.csv
│   ├── deposits.csv
│   └── bets.csv
├── sql/
│   ├── 01_create_tables.sql    # Schema + BULK INSERT load scripts
│   ├── 02_cohort_retention_by_month.sql
│   ├── 03_retention_by_bonus_type.sql
│   └── 04_retention_by_channel.sql
├── tableau/
│   └── retention_dashboard.twbx (or Tableau Public link below)
└── README.md
```

## Methodology

1. **Generate** — Python script creates a realistic player lifecycle: signup → KYC → deposit → betting activity, with retention decay parameterized by channel and bonus type
2. **Load** — SQL Server `BULK INSERT` with explicit `ROWTERMINATOR = '0x0a'` (avoids CRLF parsing issues)
3. **Cohort SQL** — CTE pipeline: monthly signup cohorts → weeks-since-signup activity → fixed week-0 cohort → weekly retention %
4. **Visualize** — Tableau retention curves segmented by bonus type and acquisition channel

## Two Bugs Worth Reading About

This project surfaced two classic retention-analysis pitfalls — both produced *impossible* numbers before being fixed:

### 1. `DATEDIFF(WEEK, ...)` counts calendar boundaries, not elapsed weeks

First version showed **more active players in week 1 than week 0** for every cohort. SQL Server's `DATEDIFF(WEEK)` counts Sunday boundary crossings — a player who signs up Friday and bets Monday (3 days later) is counted as "week 1."

**Fix:** measure elapsed days first, then bucket:

```sql
DATEDIFF(DAY, signup_date, bet_date) / 7 AS week_number  -- days 0–6 = week 0
```

### 2. Stickiness ≠ true cohort retention

Second version showed **101.7% retention** in week 1. Each week's count was an independent snapshot — players whose *first* bet landed in week 1 appeared there without ever being counted in week 0.

**Fix:** lock the cohort to players active in week 0, then track only that fixed group forward:

```sql
week0_cohort AS (
    SELECT DISTINCT c.cohort_month, a.player_id
    FROM cohort c
    JOIN activity a ON c.player_id = a.player_id
    WHERE a.week_number = 0
)
-- all later weeks JOIN back to this fixed group
```

True cohort retention is monotonically non-increasing by construction — if your retention curve ever goes up, one of these two bugs is probably why.

---

## Dashboard

📊 Tableau Public: https://public.tableau.com/app/profile/ganesh.reddy.peesari/viz/RetentionAndCohort/Dashboard1

## About

Part of my data analytics portfolio — full portfolio on [Notion](https://literate-motion-b44.notion.site/Data-Portfolio-1e3fc4aaea2f807eb1e8d078ecba9b33).

**Ganesh Reddy Peesari** · [LinkedIn](https://linkedin.com/in/ganesh-reddy-peesari-27293527b) · peesariganeshreddy@gmail.com
