/* ============================================================
   05_iconic_movies.sql
   Identifying iconic and cult movies (1985–2005)
   ============================================================

   Definitions:
   - Iconic movie:
       * Released between 1985 and 2005
       * IMDb rating >= 8.0
       * Belongs to the top 5% most-voted movies of the period
   - Cult movie:
       * High rating but significantly lower popularity
   ============================================================ */


-- 1. List of iconic movies (quality + mass popularity)
SELECT
    primaryTitle,
    CAST(startYear AS int) AS year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM vw_movies_with_ratings
WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
  AND numVotes >= 701325
  AND averageRating >= 8.0
ORDER BY numVotes DESC;


-- 2. Genre distribution of iconic movies
-- Shows which genres are most represented among iconic titles.
WITH iconic AS (
    SELECT
        primaryTitle,
        genres
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
      AND numVotes >= 701325
      AND averageRating >= 8.0
),
expanded AS (
    SELECT
        primaryTitle,
        trim(unnest(string_to_array(genres, ','))) AS genre
    FROM iconic
)
SELECT
    genre,
    COUNT(*) AS movies
FROM expanded
GROUP BY genre
ORDER BY movies DESC;


-- 3. Iconicity index by genre
-- Measures how likely a movie of a given genre is to become iconic.
WITH iconic AS (
    SELECT
        primaryTitle,
        trim(unnest(string_to_array(genres, ','))) AS genre
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
      AND numVotes >= 701325
      AND averageRating >= 8.0
),
all_movies AS (
    SELECT
        primaryTitle,
        trim(unnest(string_to_array(genres, ','))) AS genre
    FROM vw_movies_with_ratings
    WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
      AND numVotes >= 50000
)
SELECT
    a.genre,
    COUNT(DISTINCT i.primaryTitle) AS iconic_movies,
    COUNT(DISTINCT a.primaryTitle) AS total_movies,
    ROUND(
        COUNT(DISTINCT i.primaryTitle)::numeric
        / COUNT(DISTINCT a.primaryTitle) * 100,
        2
    ) AS iconicity_pct
FROM all_movies a
LEFT JOIN iconic i
    ON a.genre = i.genre
GROUP BY a.genre
HAVING COUNT(DISTINCT a.primaryTitle) >= 100
ORDER BY iconicity_pct DESC;


-- 4. Iconic vs Cult movies: size and quality comparison
SELECT
    CASE
        WHEN numVotes >= 701325 THEN 'Iconic'
        WHEN numVotes BETWEEN 50000 AND 701325 THEN 'Cult'
        ELSE 'Other'
    END AS category,
    COUNT(*) AS movies,
    ROUND(AVG(averageRating), 2) AS avg_rating
FROM vw_movies_with_ratings
WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
  AND averageRating >= 8.0
GROUP BY category
ORDER BY movies DESC;


-- 5. Top cult movies (high quality, lower popularity)
SELECT
    primaryTitle,
    CAST(startYear AS int) AS year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM vw_movies_enriched
WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
  AND averageRating >= 8.0
  AND numVotes BETWEEN 50000 AND 701325
ORDER BY averageRating DESC, numVotes DESC
LIMIT 20;


-- 6. Genre comparison: Iconic vs Cult movies
WITH classified AS (
    SELECT
        primaryTitle,
        CASE
            WHEN numVotes >= 701325 THEN 'Iconic'
            WHEN numVotes BETWEEN 50000 AND 701325 THEN 'Cult'
        END AS category,
        trim(unnest(string_to_array(genres, ','))) AS genre
    FROM vw_movies_enriched
    WHERE CAST(startYear AS int) BETWEEN 1985 AND 2005
      AND averageRating >= 8.0
      AND numVotes >= 50000
)
SELECT
    category,
    genre,
    COUNT(*) AS movies
FROM classified
GROUP BY category, genre
ORDER BY category, movies DESC;