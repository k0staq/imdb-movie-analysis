/* ============================================================
   04_scifi_case_study.sql
   Case study: Why average Sci-Fi ratings can be misleading
   ============================================================

   Goal:
   - Analyze Sci-Fi movies across decades
   - Explain why some decades show lower average ratings
     despite having iconic high-quality titles

   Key idea:
   Average ratings hide the internal distribution of quality.
   ============================================================ */


-- 1. How many Sci-Fi movies were produced per decade?
-- Shows production volume and context for later comparisons.
SELECT
    (CAST(startYear AS int) / 10) * 10 AS decade,
    COUNT(*) AS movies
FROM (
    SELECT
        startYear,
        unnest(string_to_array(genres, ',')) AS genre
    FROM vw_movies_with_ratings
) g
WHERE genre = 'Sci-Fi'
GROUP BY decade
ORDER BY decade;


-- 2. Average rating of Sci-Fi movies by decade
-- Highlights apparent quality differences between decades.
-- Only decades with sufficient historical data are included.
SELECT
    decade,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM (
    SELECT
        (CAST(startYear AS int) / 10) * 10 AS decade,
        averageRating,
        unnest(string_to_array(genres, ',')) AS genre
    FROM vw_movies_with_ratings
) g
WHERE genre = 'Sci-Fi'
  AND decade BETWEEN 1970 AND 2000
GROUP BY decade
ORDER BY avg_rating DESC;


-- 3. Top 3 Sci-Fi movies per decade (quality leaders)
-- Uses window functions to identify the strongest titles
-- based on rating and popularity.
WITH expanded AS (
    SELECT
        (CAST(startYear AS INT) / 10) * 10 AS decade,
        primaryTitle,
        CAST(startYear AS INT) AS year,
        averageRating,
        numVotes,
        trim(unnest(string_to_array(genres, ','))) AS genre
    FROM vw_movies_with_ratings
    WHERE numVotes >= 50000
),
ranked AS (
    SELECT
        decade,
        primaryTitle,
        year,
        averageRating,
        numVotes,
        ROW_NUMBER() OVER (
            PARTITION BY decade
            ORDER BY averageRating DESC, numVotes DESC
        ) AS rn
    FROM expanded
    WHERE genre = 'Sci-Fi'
      AND decade BETWEEN 1970 AND 2000
)
SELECT
    decade,
    rn AS rank,
    primaryTitle,
    year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM ranked
WHERE rn <= 3
ORDER BY decade, rank;


-- 4. Quality distribution within each decade (Top 10% vs Bottom 90%)
-- Uses percentiles to show that a small number of top movies
-- can coexist with a large volume of average or weak titles.
-- This explains why average ratings alone can be misleading.
WITH sci_fi AS (
    SELECT
        (CAST(startYear AS int) / 10) * 10 AS decade,
        primaryTitle,
        averageRating,
        numVotes
    FROM vw_movies_with_ratings
    WHERE numVotes >= 50000
      AND genres ILIKE '%Sci-Fi%'
),
percentiles AS (
    SELECT
        decade,
        PERCENTILE_CONT(0.9)
            WITHIN GROUP (ORDER BY averageRating) AS rating_p90
    FROM sci_fi
    WHERE decade BETWEEN 1970 AND 2000
    GROUP BY decade
),
classified AS (
    SELECT
        f.decade,
        f.primaryTitle,
        f.averageRating,
        f.numVotes,
        CASE
            WHEN f.averageRating >= p.rating_p90 THEN 'Top 10%'
            ELSE 'Bottom 90%'
        END AS segment
    FROM sci_fi f
    JOIN percentiles p
        ON f.decade = p.decade
)
SELECT
    decade,
    segment,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM classified
GROUP BY decade, segment
ORDER BY decade, segment;