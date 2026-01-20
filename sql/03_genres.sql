/* ============================================================
   03_genres.sql
   Genre-based analysis of movie quality
   Focus: 1990–2005
   ============================================================ */


-- 1. Average rating by genre
-- Only genres with 1000+ movies are included to ensure
-- statistically meaningful comparisons.
SELECT
    genre,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM (
    SELECT
        trim(unnest(string_to_array(genres, ','))) AS genre,
        averageRating
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
) g
GROUP BY genre
HAVING COUNT(*) >= 1000
ORDER BY avg_rating DESC;


-- 2. Best movie per genre
-- Identifies the top-rated representative of each genre
-- using both rating and popularity (minimum 50k votes).
WITH genre_movies AS (
    SELECT
        trim(unnest(string_to_array(genres, ','))) AS genre,
        primaryTitle,
        CAST(startYear AS INT) AS year,
        averageRating,
        numVotes
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
      AND numVotes >= 50000
),
ranked AS (
    SELECT
        genre,
        primaryTitle,
        year,
        averageRating,
        numVotes,
        ROW_NUMBER() OVER (
            PARTITION BY genre
            ORDER BY averageRating DESC, numVotes DESC
        ) AS rn
    FROM genre_movies
)
SELECT
    genre,
    primaryTitle,
    year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM ranked
WHERE rn = 1
ORDER BY genre;