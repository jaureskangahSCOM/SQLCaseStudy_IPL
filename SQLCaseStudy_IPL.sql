-- Q1 Find the total spending on players for each team:
SELECT TEAM, SUM(price_in_cr) AS "Total Spending"
FROM IPLPlayers
GROUP BY TEAM
ORDER BY "Total Spending" DESC;

-- Q2 Find the top 3 highest-paid "All-rounders" across all teams: 
SELECT TOP 3 Player, Team, Price_in_cr
FROM IPLPlayers
WHERE Role = 'All-rounder'
ORDER BY Price_in_cr DESC;

-- Q3 Find the highest-priced player in each team:
WiTH CTE_MP AS(
	SELECT Team, MAX(Price_in_cr) AS MaxPrice
	FROM IPLPlayers
	GROUP BY Team
)
SELECT i.TEAM, i.Player, c.MaxPrice
FROM IPLPlayers i
JOIN CTE_MP c ON i.Team = c.Team
WHERE i.Price_in_cr = c.MaxPrice;

-- Q4 Rank players by their price within each team and list the top 2 for every team:

SELECT *
FROM IPLPlayers
ORDER BY Team;

WITH RankedPlayers AS (
SELECT Player, Team, Price_in_cr,
ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Price_in_cr DESC) AS RankWithinTeam
FROM IPLPlayers
)
SELECT Player, Team, Price_in_cr,RankWithinTeam
FROM RankedPlayers
WHERE RankWithinTeam <= 2;

-- Q5 Find the most expensive player from each team, along with the second-most expensive player's name and price:
WITH RankedPlayers AS (
SELECT Player, Team, Price_in_cr,
ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Price_in_cr DESC) AS RankWithinTeam
FROM IPLPlayers
)
SELECT Team,
	MIN(CASE WHEN RankWithinTeam = 1 THEN Player END) AS MostExpensivePlayer,
	MIN(CASE WHEN RankWithinTeam = 1 THEN Price_in_cr END) AS HighestPrice,
	MIN(CASE WHEN RankWithinTeam = 2 THEN Player END) AS SecondMostExpensivePlayer,
	MIN(CASE WHEN RankWithinTeam = 2 THEN Price_in_cr END) AS SecondHighestPrice
FROM RankedPlayers
GROUP BY Team;

-- Q6 Calculate the percentage contribution of each player's price to their team's player
SELECT Player, Team, Price_in_cr,
	CAST (Price_in_cr / (SUM(Price_in_cr) OVER (PARTITION BY Team)) * 100 AS DECIMAL(10,2)) ContributionPercentage
FROM IPLPlayers;

-- Q7 Classify players as 'High', 'Medium', or 'Low' priced based on the following rules (prices in crore rupees, 1 crore = 10 million):
-- High: Price > 15
-- Medium: Price between 5 and 15
-- Low: Price < 5
-- and find out the number of players in each bracket

WITH CTE_BR AS (
	SELECT Team, Player, Price_in_cr,
		CASE
			WHEN Price_in_cr > 15 THEN 'High'
			WHEN Price_in_cr BETWEEN 5 AND 15 THEN 'Medium'
			ELSE 'Low'
		END AS PriceCategory
	FROM IPLPlayers
)
SELECT Team, PriceCategory, COUNT(*) AS 'NoOfPlayers'
FROM CTE_BR
GROUP BY Team, PriceCategory
ORDER BY Team, PriceCategory;

-- Q8 Find the average price of Indian players and compare it with overseas players using a subquery:
-- 'India%' matches both spellings in the data: 'Indian (...)' and 'India (...)'
SELECT
	'Indian' AS PlayerType,
		(SELECT AVG(Price_in_cr) 
		FROM IPLPlayers 
		WHERE Type LIKE 'India%') AS AvgPrice
UNION ALL
SELECT
	'Overseas' AS PlayerType,
		(SELECT AVG(Price_in_cr) 
		FROM IPLPlayers 
		WHERE Type LIKE 'Overseas%') AS AvgPrice;
