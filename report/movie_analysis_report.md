🎬 Movie Ratings Analysis (IMDb)
Executive Summary

This project analyzes IMDb movie ratings with a focus on long-term quality,
popularity, and genre dynamics. Using SQL for data extraction and Python for
visualization, the analysis examines how perceived movie quality evolved over time,
why certain decades stand out, and what differentiates iconic films from cult classics.

The results suggest that the 1990s represent a peak period in average movie quality,
while popularity and quality show only a moderate correlation.

1. Average Movie Rating Over Time
<img src="figures/avg_rating_over_time.png" width="800">
This section examines long-term trends in perceived movie quality using average IMDb ratings.

The chart shows a gradual increase in average ratings from the 1970s,
with a clear peak during the 1990s and early 2000s.
This pattern suggests a sustained period of higher-quality releases rather than isolated outliers.
The apparent decline after 2005 is primarily driven by incomplete data and lower vote counts,
not by a true drop in movie quality.
For this reason, later decades are interpreted cautiously and analyzed separately where appropriate.

2. 1990s vs 2010s – Quality Comparison
<img src="figures/rating_90s_vs_2010s.png" width="600">

Despite having a significantly larger number of qualifying movies,
the 1990s achieve a higher average IMDb rating than the 2010s.
This strengthens the conclusion that the 1990s represent a particularly strong era for cinema,
even under stricter data volume and popularity constraints.

3. Genre Iconicity Index (1985–2005)
<img src="figures/genre_iconicity.png" width="700">

Crime and Drama genres show the highest likelihood of producing iconic movies,
defined by the combination of high ratings and exceptional popularity.
In contrast, Comedy and Horror generate a high volume of films but rarely achieve
long-term iconic status.

4. Iconic vs Cult Movies by Genre
<img src="figures/iconic_vs_cult_by_genre.png" width="700">

Iconic movies are dominated by Drama, Crime, and Action,
reflecting broad mainstream appeal and wide cultural recognition.
Cult movies, on the other hand, are more prevalent in Animation, War, and Romance,
suggesting stronger niche audiences and long-term appreciation rather than mass popularity.

Conclusion

This analysis demonstrates that average ratings alone can be misleading without proper context.
By segmenting movies by popularity, genre, and era, deeper patterns emerge in how films achieve
long-term recognition and cultural impact.

The project emphasizes analytical decision-making, bias-aware filtering, and clear storytelling
over raw metric reporting.

This project was designed to reflect real-world analytical work:
defining meaningful questions, applying appropriate constraints,
and communicating insights clearly to both technical and non-technical audiences.