select * 
from T20I
-- Columns in imported data:
-- Team 1, Team 2, Winner, Margin, MatchDate, Ground

--Q1 Identify mathces played between two specific teams (eg: India and South Africa) in 2024 and their results:
SELECT *
FROM T20I
WHERE (Team1 = 'South Africa' AND Team2 = 'India') OR (Team2 = 'South Africa' AND Team1 = 'India') AND YEAR(MatchDate) = 2024

--Q2 Find the team with the highest number of wins in 2024 and the total matches won:
SELECT TOP 1 Winner, COUNT(Winner) as 'NumberofWins' 
FROM T20I
WHERE YEAR(MatchDate) = 2024
GROUP BY Winner
ORDER BY NumberofWins DESC

--Q3 Rank the teams based on the total number of wins in 2024:
SELECT Winner, COUNT(Winner) as 'NumberofWins', DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS 'RANK_ASSIGNED'
FROM T20I
WHERE YEAR(MatchDate) = 2024
GROUP BY Winner

--Q4 Which team had the highest average margin (in runs), and what was the average margin:
SELECT TOP 1 Winner, AVG(CAST(SUBSTRING(Margin, 1, CHARINDEX(' ', Margin) -1 ) as INT)) as AVG_Margins
FROM T20I
WHERE Margin LIKE '%runs'
GROUP BY Winner
ORDER BY AVG_Margins DESC

--Q5 List all matches where the winning margin was greater than the average margin across all matches
WITH CTE_AVGMargin AS(
SELECT AVG(CAST(SUBSTRING(Margin, 1, CHARINDEX(' ', Margin) -1 ) as INT)) as AVG_Margin
FROM T20I
WHERE Margin LIKE '%runs'
)
SELECT T.Team1, T.Team2, T.Winner, T.Margin
FROM T20I AS T LEFT JOIN CTE_AVGMargin AS A ON 1 = 1
WHERE T.Margin LIKE '%runs' AND CAST(SUBSTRING(Margin, 1, CHARINDEX(' ', Margin) -1 ) as INT) > A.AVG_Margin


--Q6 FIND the team with the most wins when chasing a target (wins by wickets):

SELECT Winner, WinWhileChasing
FROM (
		SELECT Winner, COUNT(*) AS WinWhileChasing, RANK() OVER( ORDER BY COUNT(*) DESC) AS RK
		FROM T20I
		WHERE Margin LIKE '%wickets' AND Winner NOT IN ('tied', 'no result')
		GROUP BY Winner
	) AS T
WHERE RK = 1

--Q7 Head to Head record between two celected teams (eg: England and Australia):
DECLARE @TeamA VARCHAR (25) = 'England';
DECLARE @TeamB VARCHAR (25) = 'Australia';

SELECT Winner, Count(*) as Matches
FROM T20I
WHERE (Team1 = @TeamA AND Team2 = @TeamB) OR (Team2 = @TeamA AND Team1 = @TeamB)
GROUP BY Winner

-- Q8 Identify the month in 2024 with the highest number of T20 I matches played:
SELECT YEAR(MatchDate) AS YEARPlayed, DATENAME(MONTH, MatchDate) as MonthName, COUNT(*) AS MatchesPlayed
FROM T20I 
WHERE YEAR(MatchDate) = 2024
GROUP BY YEAR(MatchDate), DATENAME(MONTH, MatchDate)
ORDER BY MatchesPlayed DESC

--Q9 How many matches did each team play in 2024 and what was ther win percentage:
WITH CTE_Matches_Played as (
	SELECT Team, COUNT(*) AS MatchesPlayed
	FROM ( 
			SELECT Team1 as Team
			FROM T20I
			WHERE YEAR (MatchDate) = 2024
			UNION ALL 
			SELECT Team2 as Team
			FROM T20I
			WHERE YEAR (MatchDate) = 2024
		) AS T
	GROUP BY Team
	), 
CTE_Wins AS (
	SELECT Winner AS Team, COUNT(*) AS Wins
	FROM T20I
	WHERE YEAR (MatchDate) = 2024 and Winner NOT IN ('tied', 'no result')
	GROUP BY Winner
) 
SELECT m.Team, m.MatchesPlayed, ISNULL (w.Wins, 0) AS Wins, CAST(ISNULL (w.Wins, 0) *100.0/m.MatchesPlayed AS DECIMAL(5,2)) as 'Win%'
FROM CTE_Matches_Played AS m LEFT JOIN CTE_Wins AS w ON m.Team=w.Team
ORDER BY [Win%] DESC

--Q10 Identify the most successfull team at each ground (teams with most wins per ground):
WITH CTE_WinsPerGround AS (
	SELECT Ground, Winner, Wins, RANK () OVER (PARTITION BY Ground Order By Wins DESC) AS rn
	FROM ( 
			SELECT Ground, Winner, Count(*) as Wins
			FROM T20I
			WHERE Winner NOT IN ('tied', 'no result')
			Group By Ground, Winner
	) as t
)
SELECT Ground, Winner AS MostSuccessful, Wins
FROM CTE_WinsPerGround 
WHERE rn = 1
ORDER BY Ground 