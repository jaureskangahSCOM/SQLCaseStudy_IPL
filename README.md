# IPL player prices: a SQL case study

Eight business-style questions answered in T-SQL on a table of **228 cricket players and 10 teams** from the Indian Premier League (IPL): who spends the most, on whom, and how concentrated the spending is.

Prices are in **crore rupees** (1 crore = 10 million). Every result below comes from the data in this repository.

## Key findings

- **Budgets are nearly equal, but the way they are spent is not.** Eight of the ten teams spent between 118.95 and 119.90 crore. The most expensive player takes from about 14% to 22.5% of a team's total.
- **A few players take a large share.** The 21 players priced above 15 crore are 9% of the players and 34% of all spending.
- **Overseas players cost more on average:** 5.64 crore, against 4.97 for Indian players.

## How to run it

In SQL Server, using an empty database:

1. Run `IPL_InsertData.sql` to create and fill the `IPLPlayers` table.
2. Run `SQLCaseStudy_IPL.sql` to get the answers to the eight questions.

## Questions and results

| # | Question | SQL techniques |
|---|---|---|
| 1 | [Total spending per team](#1-total-spending-per-team) | `SUM`, `GROUP BY` |
| 2 | [Top 3 highest-paid all-rounders](#2-top-3-highest-paid-all-rounders) | `TOP`, `ORDER BY` |
| 3 | [Highest-priced player in each team](#3-highest-priced-player-in-each-team) | CTE, `JOIN` |
| 4 | [Top 2 players in each team](#4-top-2-players-in-each-team) | `ROW_NUMBER`, `PARTITION BY` |
| 5 | [Most and second-most expensive player, side by side](#5-most-and-second-most-expensive-player-side-by-side) | Conditional aggregation |
| 6 | [Each player's share of team spending](#6-each-players-share-of-team-spending) | `SUM() OVER` |
| 7 | [Players by price tier](#7-players-by-price-tier) | `CASE`, `GROUP BY` |
| 8 | [Indian and overseas players compared](#8-indian-and-overseas-players-compared) | Subqueries, `UNION ALL` |

### 1. Total spending per team

| Team | Total (crore) |
|---|---:|
| Lucknow Super Giants | 119.90 |
| Gujarat Titans | 119.85 |
| Mumbai Indians | 119.80 |
| Sunrisers Hyderabad | 119.80 |
| Punjab Kings | 119.65 |
| Royal Challengers Bengaluru | 119.25 |
| Chennai Super Kings | 119.20 |
| Rajasthan Royals | 118.95 |
| Delhi Capitals | 116.55 |
| Kolkata Knight Riders | 107.95 |

### 2. Top 3 highest-paid all-rounders

| Player | Team | Price (crore) |
|---|---|---:|
| Ravindra Jadeja | Chennai Super Kings | 18.00 |
| Hardik Pandya | Mumbai Indians | 16.35 |
| Abhishek Sharma | Sunrisers Hyderabad | 14.00 |

### 3. Highest-priced player in each team

The query returns 12 rows for 10 teams, because two teams have a tie at the top.

| Team | Player | Price (crore) |
|---|---|---:|
| Lucknow Super Giants | Rishabh Pant | 27.00 |
| Punjab Kings | Shreyas Iyer | 26.75 |
| Kolkata Knight Riders | Venkatesh Iyer | 23.75 |
| Sunrisers Hyderabad | Heinrich Klaasen | 23.00 |
| Royal Challengers Bengaluru | Virat Kohli | 21.00 |
| Chennai Super Kings | Ruturaj Gaikwad and Ravindra Jadeja (tie) | 18.00 |
| Gujarat Titans | Rashid Khan | 18.00 |
| Mumbai Indians | Jasprit Bumrah | 18.00 |
| Rajasthan Royals | Sanju Samson and Yashasvi Jaiswal (tie) | 18.00 |
| Delhi Capitals | Axar Patel | 16.50 |

### 4. Top 2 players in each team

`ROW_NUMBER` ranks the players inside each team, and the query keeps ranks 1 and 2: 20 rows, two per team. The players are the ones shown side by side in question 5.

### 5. Most and second-most expensive player, side by side

| Team | Most expensive | Price | Second | Price |
|---|---|---:|---|---:|
| Lucknow Super Giants | Rishabh Pant | 27.00 | Nicholas Pooran | 21.00 |
| Punjab Kings | Shreyas Iyer | 26.75 | Arshdeep Singh * | 18.00 |
| Kolkata Knight Riders | Venkatesh Iyer | 23.75 | Rinku Singh | 13.00 |
| Sunrisers Hyderabad | Heinrich Klaasen | 23.00 | Pat Cummins | 18.00 |
| Royal Challengers Bengaluru | Virat Kohli | 21.00 | Josh Hazlewood | 12.50 |
| Chennai Super Kings | Ruturaj Gaikwad * | 18.00 | Ravindra Jadeja * | 18.00 |
| Gujarat Titans | Rashid Khan | 18.00 | Shubman Gill | 16.50 |
| Mumbai Indians | Jasprit Bumrah | 18.00 | Suryakumar Yadav * | 16.35 |
| Rajasthan Royals | Sanju Samson * | 18.00 | Yashasvi Jaiswal * | 18.00 |
| Delhi Capitals | Axar Patel | 16.50 | KL Rahul | 14.00 |

\* **Ties.** `ROW_NUMBER` always keeps exactly two players, so when prices are equal the choice or the order is arbitrary and can change between runs. Yuzvendra Chahal (Punjab Kings, 18.00) and Hardik Pandya (Mumbai Indians, 16.35) are tied for second place but not shown. `DENSE_RANK` would keep every tied player.

### 6. Each player's share of team spending

The query returns all 228 players. The five largest shares:

| Player | Team | Price (crore) | Share of team spending |
|---|---|---:|---:|
| Rishabh Pant | Lucknow Super Giants | 27.00 | 22.52% |
| Shreyas Iyer | Punjab Kings | 26.75 | 22.36% |
| Venkatesh Iyer | Kolkata Knight Riders | 23.75 | 22.00% |
| Heinrich Klaasen | Sunrisers Hyderabad | 23.00 | 19.20% |
| Virat Kohli | Royal Challengers Bengaluru | 21.00 | 17.61% |

### 7. Players by price tier

High: above 15 crore. Medium: 5 to 15. Low: below 5. The query returns one row per team and tier; they are shown here as columns.

| Team | High | Medium | Low |
|---|---:|---:|---:|
| Chennai Super Kings | 2 | 5 | 18 |
| Delhi Capitals | 1 | 8 | 14 |
| Gujarat Titans | 3 | 4 | 18 |
| Kolkata Knight Riders | 1 | 5 | 15 |
| Lucknow Super Giants | 2 | 5 | 17 |
| Mumbai Indians | 4 | 5 | 14 |
| Punjab Kings | 3 | 3 | 19 |
| Rajasthan Royals | 2 | 6 | 12 |
| Royal Challengers Bengaluru | 1 | 9 | 12 |
| Sunrisers Hyderabad | 2 | 6 | 12 |
| **All teams** | **21** | **56** | **151** |

### 8. Indian and overseas players compared

| Players | Average price (crore) |
|---|---:|
| Indian (156 players) | 4.97 |
| Overseas (72 players) | 5.64 |

The data spells the first group in two ways, `Indian (...)` and `India (...)`. Filtering on `'India%'` keeps both; `'Indian%'` would miss 7 players and give 5.16.
