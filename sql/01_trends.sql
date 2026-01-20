/* ============================================================
   01_trends.sql
   Movie rating trends over time
   Focus: overall trends and the 1990–2005 era
   ============================================================ */

-- How did average movie ratings and production volume change over time?
-- No vote threshold applied to show overall industry trends.
SELECT
    startYear AS year,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM vw_movies_with_ratings
GROUP BY startYear
HAVING COUNT(*) >= 100
ORDER BY startYear;


-- How do average ratings differ by decade?
-- Only decades with significant volume (5000+ movies) are included.
SELECT
    (CAST(startYear AS INT) / 10) * 10 AS decade,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM vw_movies_with_ratings
GROUP BY (CAST(startYear AS INT) / 10) * 10
HAVING COUNT(*) >= 5000
ORDER BY decade;


-- Which years produced the highest-rated movies during 1990–2005?
-- Only popular movies (50k+ votes) and years with enough titles (20+) are included.
SELECT
    CAST(startYear AS int) AS year,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM vw_movies_with_ratings
WHERE CAST(startYear AS int) BETWEEN 1990 AND 2005
  AND numVotes >= 50000
GROUP BY year
HAVING COUNT(*) >= 20
ORDER BY avg_rating DESC;


-- Which years were the weakest by average rating during 1990–2005?
SELECT
    CAST(startYear AS int) AS year,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM vw_movies_with_ratings
WHERE CAST(startYear AS int) BETWEEN 1990 AND 2005
  AND numVotes >= 50000
GROUP BY year
HAVING COUNT(*) >= 20
ORDER BY avg_rating ASC;


-- Top-rated movies from the 1990–2005 era (minimum 100k votes)
SELECT
    primaryTitle,
    CAST(startYear AS INT) AS year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM vw_movies_with_ratings
WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
  AND numVotes >= 100000
ORDER BY rating DESC
LIMIT 20;


-- Worst-rated popular movies from the 1990–2005 era (minimum 100k votes)
SELECT
    primaryTitle,
    CAST(startYear AS INT) AS year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM vw_movies_with_ratings
WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
  AND numVotes >= 100000
ORDER BY rating
LIMIT 20;


-- Does movie runtime correlate with higher ratings?
-- Movies are bucketed by length:
--   Short    < 90 minutes
--   Standard 90–119 minutes
--   Long     120+ minutes
-- Only movies with at least 50k votes are included.
SELECT
    length_bucket,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM (
    SELECT
        CASE
            WHEN CAST(runtimeMinutes AS int) < 90 THEN 'Short'
            WHEN CAST(runtimeMinutes AS int) BETWEEN 90 AND 119 THEN 'Standard'
            ELSE 'Long'
        END AS length_bucket,
        averageRating
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS int) BETWEEN 1990 AND 2005
      AND numVotes >= 50000
) t
GROUP BY length_bucket
ORDER BY
    CASE length_bucket
        WHEN 'Short' THEN 1
        WHEN 'Standard' THEN 2
        ELSE 3
    END;