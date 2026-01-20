/* ============================================================
   02_popularity_vs_quality.sql
   Relationship between popularity (votes) and perceived quality
   Focus: 1990–2005 and generational comparison
   ============================================================ */

-- Most popular movies from the 1990–2005 era
-- Shows titles with the highest audience reach (100k+ votes)
SELECT
    primaryTitle,
    CAST(startYear AS INT) AS year,
    ROUND(averageRating, 2) AS rating,
    numVotes
FROM vw_movies_with_ratings
WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
  AND numVotes >= 100000
ORDER BY numVotes DESC
LIMIT 20;


-- Is popularity correlated with quality?
-- Pearson correlation between number of votes and average rating
SELECT
    CORR(numVotes, averageRating) AS corr_votes_rating
FROM vw_movies_with_ratings
WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
  AND numVotes >= 100000;


-- Do mass hits differ from critically acclaimed movies?
-- Classification logic:
--   Mass hit     = very high popularity (500k+ votes)
--   Critical hit = high rating (8.5+) but not mass popularity
--   Other        = remaining movies
SELECT
    CASE
        WHEN numVotes >= 500000 THEN 'Mass hit'
        WHEN averageRating >= 8.5 THEN 'Critical hit'
        ELSE 'Other'
    END AS category,
    COUNT(*) AS movies,
    ROUND(AVG(averageRating), 2) AS avg_rating
FROM vw_movies_with_ratings
WHERE CAST(startYear AS INT) BETWEEN 1990 AND 2005
GROUP BY category
ORDER BY movies DESC;


-- Generational comparison: 1990s vs 2010s
-- Only movies with 50k+ votes are included to ensure fair comparison,
-- as recent decades contain fewer high-engagement titles.
SELECT
    period,
    ROUND(AVG(averageRating), 2) AS avg_rating,
    COUNT(*) AS movies
FROM (
    SELECT
        CASE
            WHEN CAST(startYear AS int) BETWEEN 1990 AND 1999 THEN '1990s'
            WHEN CAST(startYear AS int) BETWEEN 2010 AND 2019 THEN '2010s'
        END AS period,
        averageRating,
        numVotes
    FROM vw_movies_with_ratings
) t
WHERE period IS NOT NULL
  AND numVotes >= 50000
GROUP BY period;