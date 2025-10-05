USE imdb;

-- Q1. Find the total number of rows in each table of the schema?
-- Type your code below:
SELECT 'director_mapping' AS table_name, COUNT(*) AS num_rows FROM director_mapping
UNION ALL
SELECT 'genre' AS table_name, COUNT(*) AS num_rows FROM genre
UNION ALL
SELECT 'movie' AS table_name, COUNT(*) AS num_rows FROM movie
UNION ALL
SELECT 'names' AS table_name, COUNT(*) AS num_rows FROM names
UNION ALL
SELECT 'ratings' AS table_name, COUNT(*) AS num_rows FROM ratings
UNION ALL
SELECT 'role_mapping' AS table_name, COUNT(*) AS num_rows FROM role_mapping;
-- Q2. Which columns in the movie table have null values?
-- Type your code below:
SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS id_nulls,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END) AS title_nulls,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END) AS year_nulls,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END) AS date_published_nulls,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) AS duration_nulls,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS country_nulls,
    SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END) AS worlwide_gross_income_nulls,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END) AS languages_nulls,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END) AS production_company_nulls
FROM movie;
-- Q3. Find the total number of movies released each year? How does the trend look month wise? (Output expected)
/* Output format for the first part:

+---------------+-------------------+
| Year			|	number_of_movies|
+-------------------+----------------
|	2017		|	2134			|
|	2018		|		.			|
|	2019		|		.			|
+---------------+-------------------+


Output format for the second part of the question:
+---------------+-------------------+
|	month_num	|	number_of_movies|
+---------------+----------------
|	1			|	 134			|
|	2			|	 231			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

-- Total number of movies released each year
SELECT
    year AS Year,
    COUNT(id) AS number_of_movies
FROM movie
GROUP BY year
ORDER BY year;

-- Trend month-wise
SELECT
    MONTH(date_published) AS month_num,
    COUNT(id) AS number_of_movies
FROM movie
GROUP BY MONTH(date_published)
ORDER BY month_num;
-- Q4. How many movies were produced in the USA or India in the year 2019??
-- Type your code below:
SELECT
    COUNT(DISTINCT id) AS movie_count
FROM movie
WHERE year = 2019 AND (country LIKE '%USA%' OR country LIKE '%India%');
-- Q5. Find the unique list of the genres present in the data set?
-- Type your code below:
SELECT DISTINCT genre
FROM genre;
-- Q6.Which genre had the highest number of movies produced overall?
-- Type your code below:
SELECT
    g.genre,
    COUNT(m.id) AS movie_count
FROM genre AS g
JOIN movie AS m ON g.movie_id = m.id
GROUP BY g.genre
ORDER BY movie_count DESC
LIMIT 1;
-- Q7. How many movies belong to only one genre?
-- Type your code below:
WITH MovieGenreCount AS (
    SELECT
        movie_id,
        COUNT(genre) AS genre_count
    FROM genre
    GROUP BY movie_id
)
SELECT
    COUNT(movie_id) AS movies_with_one_genre
FROM MovieGenreCount
WHERE genre_count = 1;
-- Q8.What is the average duration of movies in each genre?
-- (Note: The same movie can belong to multiple genres.)


/* Output format:

+---------------+-------------------+
| genre			|	avg_duration	|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT
    g.genre,
    ROUND(AVG(m.duration), 2) AS avg_duration
FROM genre AS g
JOIN movie AS m ON g.movie_id = m.id
GROUP BY g.genre
ORDER BY avg_duration DESC;
-- Q9.What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced?
-- (Hint: Use the Rank function)


/* Output format:
+---------------+-------------------+---------------------+
| genre			|		movie_count	|		genre_rank    |
+---------------+-------------------+---------------------+
|drama			|	2312			|			2		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
WITH GenreMovieCount AS (
    SELECT
        genre,
        COUNT(movie_id) AS movie_count
    FROM genre
    GROUP BY genre
)
SELECT
    genre,
    movie_count,
    RANK() OVER (ORDER BY movie_count DESC) AS genre_rank
FROM GenreMovieCount
WHERE genre = 'Thriller';
-- Q10.  Find the minimum and maximum values in  each column of the ratings table except the movie_id column?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
| min_avg_rating|	max_avg_rating	|	min_total_votes   |	max_total_votes 	 |min_median_rating|max_median_rating|
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
|		0		|			5		|	       177		  |	   2000	    		 |		0	       |	8			 |
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+*/
-- Type your code below:
SELECT
    MIN(avg_rating) AS min_avg_rating,
    MAX(avg_rating) AS max_avg_rating,
    MIN(total_votes) AS min_total_votes,
    MAX(total_votes) AS max_total_votes,
    MIN(median_rating) AS min_median_rating,
    MAX(median_rating) AS max_median_rating
FROM ratings;
-- Q11. Which are the top 10 movies based on average rating?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		movie_rank    |
+---------------+-------------------+---------------------+
| Fan			|		9.6			|			5	  	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
-- Keep in mind that multiple movies can be at the same rank. You only have to find out the top 10 movies (if there are more than one movies at the 10th place, consider them all.)
WITH MovieRank AS (
    SELECT
        m.title,
        r.avg_rating,
        DENSE_RANK() OVER (ORDER BY r.avg_rating DESC) AS movie_rank
    FROM movie AS m
    JOIN ratings AS r ON m.id = r.movie_id
)
SELECT
    title,
    avg_rating,
    movie_rank
FROM MovieRank
WHERE movie_rank <= 10
ORDER BY movie_rank, title;
-- Q12. Summarise the ratings table based on the movie counts by median ratings.
/* Output format:

+---------------+-------------------+
| median_rating	|	movie_count		|
+-------------------+----------------
|	1			|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
-- Order by is good to have
SELECT
    median_rating,
    COUNT(movie_id) AS movie_count
FROM ratings
GROUP BY median_rating
ORDER BY median_rating;
-- Q13. Which production house has produced the most number of hit movies (average rating > 8)??
/* Output format:
+------------------+-------------------+---------------------+
|production_company|movie_count	       |	prod_company_rank|
+------------------+-------------------+---------------------+
| The Archers	   |		1		   |			1	  	 |
+------------------+-------------------+---------------------+*/
-- Type your code below:
WITH ProductionCompanyHitMovies AS (
    SELECT
        m.production_company,
        COUNT(m.id) AS movie_count,
        RANK() OVER (ORDER BY COUNT(m.id) DESC) AS prod_company_rank
    FROM movie AS m
    JOIN ratings AS r ON m.id = r.movie_id
    WHERE r.avg_rating > 8 AND m.production_company IS NOT NULL
    GROUP BY m.production_company
)
SELECT
    production_company,
    movie_count,
    prod_company_rank
FROM ProductionCompanyHitMovies
WHERE prod_company_rank = 1;
-- Q14. How many movies released in each genre during March 2017 in the USA had more than 1,000 votes?
/* Output format:

+---------------+-------------------+
| genre			|	movie_count		|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT
    g.genre,
    COUNT(DISTINCT m.id) AS movie_count
FROM movie AS m
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE
    m.country LIKE '%USA%'
    AND YEAR(m.date_published) = 2017
    AND MONTH(m.date_published) = 3
    AND r.total_votes > 1000
GROUP BY g.genre
ORDER BY movie_count DESC;
-- Q15. Find movies of each genre that start with the word ‘The’ and which have an average rating > 8?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		genre	      |
+---------------+-------------------+---------------------+
| Theeran		|		8.3			|		Thriller	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
SELECT
    m.title,
    r.avg_rating,
    g.genre
FROM movie AS m
JOIN ratings AS r ON m.id = r.movie_id
JOIN genre AS g ON m.id = g.movie_id
WHERE
    m.title LIKE 'The%' AND r.avg_rating > 8
ORDER BY m.title, g.genre;
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
-- Type your code below:
SELECT
    COUNT(DISTINCT m.id) AS movie_count
FROM movie AS m
JOIN ratings AS r ON m.id = r.movie_id
WHERE
    m.date_published BETWEEN '2018-04-01' AND '2019-04-01'
    AND r.median_rating = 8;
    -- Q17. Do German movies get more votes than Italian movies?
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
-- Type your code below:
WITH CountryVotes AS (
    SELECT
        SUM(CASE WHEN m.country LIKE '%Germany%' THEN r.total_votes ELSE 0 END) AS german_votes,
        SUM(CASE WHEN m.country LIKE '%Italy%' THEN r.total_votes ELSE 0 END) AS italian_votes
    FROM movie AS m
    JOIN ratings AS r ON m.id = r.movie_id
)
SELECT
    CASE
        WHEN german_votes > italian_votes THEN 'Yes'
        ELSE 'No'
    END AS German_movies_get_more_votes
FROM CountryVotes;
-- Q18. Which columns in the names table have null values??
/*Hint: You can find null values for individual columns or follow below output format
+---------------+-------------------+---------------------+----------------------+
| name_nulls	|	height_nulls	|date_of_birth_nulls  |known_for_movies_nulls|
+---------------+-------------------+---------------------+----------------------+
|		0		|			123		|	       1234		  |	   12345	    	 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:
SELECT
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS name_nulls,
    SUM(CASE WHEN height IS NULL THEN 1 ELSE 0 END) AS height_nulls,
    SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS date_of_birth_nulls,
    SUM(CASE WHEN known_for_movies IS NULL THEN 1 ELSE 0 END) AS known_for_movies_nulls
FROM names;
-- Q19. Who are the top three directors in the top three genres whose movies have an average rating > 8?
-- (Hint: The top three genres would have the most number of movies with an average rating > 8.)
/* Output format:

+---------------+-------------------+
| director_name	|	movie_count		|
+---------------+-------------------|
|James Mangold	|		4			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
WITH TopGenres AS (
    SELECT
        g.genre,
        COUNT(g.movie_id) AS movie_count
    FROM genre AS g
    JOIN ratings AS r ON g.movie_id = r.movie_id
    WHERE r.avg_rating > 8
    GROUP BY g.genre
    ORDER BY movie_count DESC
    LIMIT 3
)
SELECT
    n.name AS director_name,
    COUNT(DISTINCT dm.movie_id) AS movie_count
FROM names AS n
JOIN director_mapping AS dm ON n.id = dm.name_id
JOIN genre AS g ON dm.movie_id = g.movie_id
JOIN ratings AS r ON dm.movie_id = r.movie_id
WHERE
    g.genre IN (SELECT genre FROM TopGenres)
    AND r.avg_rating > 8
GROUP BY n.name
ORDER BY movie_count DESC
LIMIT 3;
-- Q20. Who are the top two actors whose movies have a median rating >= 8?
/* Output format:

+---------------+-------------------+
| actor_name	|	movie_count		|
+-------------------+----------------
|Christain Bale	|		10			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT
    n.name AS actor_name,
    COUNT(DISTINCT rm.movie_id) AS movie_count
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN ratings AS r ON rm.movie_id = r.movie_id
WHERE
    rm.category = 'actor' AND r.median_rating >= 8
GROUP BY n.name
ORDER BY movie_count DESC
LIMIT 2;
-- Q21. Which are the top three production houses based on the number of votes received by their movies?
/* Output format:
+------------------+--------------------+---------------------+
|production_company|vote_count			|		prod_comp_rank|
+------------------+--------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:
WITH ProductionCompanyVotes AS (
    SELECT
        m.production_company,
        SUM(r.total_votes) AS vote_count,
        RANK() OVER (ORDER BY SUM(r.total_votes) DESC) AS prod_comp_rank
    FROM movie AS m
    JOIN ratings AS r ON m.id = r.movie_id
    WHERE m.production_company IS NOT NULL
    GROUP BY m.production_company
)
SELECT
    production_company,
    vote_count,
    prod_comp_rank
FROM ProductionCompanyVotes
WHERE prod_comp_rank <= 3;
-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?
-- Note: The actor should have acted in at least five Indian movies.
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actor_name	|	total_votes		|	movie_count		  |	actor_avg_rating 	 |actor_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Yogi Babu	|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH ActorIndianMovieRatings AS (
    SELECT
        n.name AS actor_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(DISTINCT rm.movie_id) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes) AS actor_avg_rating
    FROM names AS n
    JOIN role_mapping AS rm ON n.id = rm.name_id
    JOIN movie AS m ON rm.movie_id = m.id
    JOIN ratings AS r ON m.id = r.movie_id
    WHERE
        rm.category = 'actor'
        AND m.country LIKE '%India%'
    GROUP BY n.name
    HAVING COUNT(DISTINCT rm.movie_id) >= 5
)
SELECT
    actor_name,
    total_votes,
    movie_count,
    ROUND(actor_avg_rating, 2) AS actor_avg_rating,
    RANK() OVER (ORDER BY actor_avg_rating DESC, total_votes DESC) AS actor_rank
FROM ActorIndianMovieRatings
ORDER BY actor_rank
LIMIT 1; -- To get the top actor
-- Q23.Find out the top five actresses in Hindi movies released in India based on their average ratings?
-- Note: The actresses should have acted in at least three Indian movies.
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	actress_avg_rating 	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Tabu		|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH ActressIndianHindiMovieRatings AS (
    SELECT
        n.name AS actress_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(DISTINCT rm.movie_id) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes) AS actress_avg_rating
    FROM names AS n
    JOIN role_mapping AS rm ON n.id = rm.name_id
    JOIN movie AS m ON rm.movie_id = m.id
    JOIN ratings AS r ON m.id = r.movie_id
    WHERE
        rm.category = 'actress'
        AND m.country LIKE '%India%'
        AND m.languages LIKE '%Hindi%'
    GROUP BY n.name
    HAVING COUNT(DISTINCT rm.movie_id) >= 3
)
SELECT
    actress_name,
    total_votes,
    movie_count,
    ROUND(actress_avg_rating, 2) AS actress_avg_rating,
    RANK() OVER (ORDER BY actress_avg_rating DESC, total_votes DESC) AS actress_rank
FROM ActressIndianHindiMovieRatings
ORDER BY actress_rank
LIMIT 5;
/* Q24. Consider thriller movies having at least 25,000 votes. Classify them according to their average ratings in
   the following categories:

			Rating > 8: Superhit
			Rating between 7 and 8: Hit
			Rating between 5 and 7: One-time-watch
			Rating < 5: Flop

    Note: Sort the output by average ratings (desc).
--------------------------------------------------------------------------------------------*/
/* Output format:
+---------------+-------------------+
| movie_name	|	movie_category	|
+---------------+-------------------+
|	Get Out		|			Hit		|
|		.		|			.		|
|		.		|			.		|
+---------------+-------------------+*/

-- Type your code below:
SELECT
    m.title AS movie_name,
    CASE
        WHEN r.avg_rating > 8 THEN 'Superhit'
        WHEN r.avg_rating BETWEEN 7 AND 8 THEN 'Hit'
        WHEN r.avg_rating BETWEEN 5 AND 7 THEN 'One-time-watch'
        ELSE 'Flop'
    END AS movie_category
FROM movie AS m
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE
    g.genre = 'Thriller'
    AND r.total_votes >= 25000
ORDER BY r.avg_rating DESC;
-- Q25. What is the genre-wise running total and moving average of the average movie duration?
-- (Note: You need to show the output table in the question.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+
| genre			|	avg_duration	|running_total_duration|moving_avg_duration  |
+---------------+-------------------+---------------------+----------------------+
|	comdy		|			145		|	       106.2	  |	   128.42	    	 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:
SELECT
    g.genre,
    ROUND(AVG(m.duration), 2) AS avg_duration,
    ROUND(SUM(AVG(m.duration)) OVER (ORDER BY g.genre ROWS UNBOUNDED PRECEDING), 2) AS running_total_duration,
    ROUND(AVG(AVG(m.duration)) OVER (ORDER BY g.genre ROWS UNBOUNDED PRECEDING), 2) AS moving_avg_duration
FROM genre AS g
JOIN movie AS m ON g.movie_id = m.id
GROUP BY g.genre
ORDER BY g.genre;
-- Q26. Which are the five highest-grossing movies of each year that belong to the top three genres?
-- (Note: The top 3 genres would have the most number of movies.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| genre			|	year			|	movie_name		  |worldwide_gross_income|movie_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	comedy		|			2017	|	       indian	  |	   $103244842	     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

-- Top 3 Genres based on most number of movies
WITH Top3Genres AS (
    SELECT
        genre,
        COUNT(movie_id) AS movie_count
    FROM genre
    GROUP BY genre
    ORDER BY movie_count DESC
    LIMIT 3
),
MovieGross AS (
    SELECT
        g.genre,
        m.year,
        m.title AS movie_name,
        CAST(REPLACE(REPLACE(IFNULL(m.worlwide_gross_income, '$0'), '$', ''), ',', '') AS DECIMAL(15, 2)) AS worldwide_gross_income
    FROM movie AS m
    JOIN genre AS g ON m.id = g.movie_id
    WHERE g.genre IN (SELECT genre FROM Top3Genres) AND m.worlwide_gross_income IS NOT NULL
),
RankedMovieGross AS (
    SELECT
        genre,
        year,
        movie_name,
        worldwide_gross_income,
        ROW_NUMBER() OVER (PARTITION BY genre, year ORDER BY worldwide_gross_income DESC) AS movie_rank
    FROM MovieGross
)
SELECT
    genre,
    year,
    movie_name,
    CONCAT('$', worldwide_gross_income) AS worldwide_gross_income,
    movie_rank
FROM RankedMovieGross
WHERE movie_rank <= 5
ORDER BY genre, year, movie_rank;
-- Q27.  Which are the top two production houses that have produced the highest number of hits (median rating >= 8) among multilingual movies?
/* Output format:
+-------------------+-------------------+---------------------+
|production_company |movie_count		|		prod_comp_rank|
+-------------------+-------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:
WITH MultilingualHitProductionHouses AS (
    SELECT
        m.production_company,
        COUNT(DISTINCT m.id) AS movie_count
    FROM movie AS m
    JOIN ratings AS r ON m.id = r.movie_id
    WHERE
        POSITION(',' IN m.languages) > 0
        AND r.median_rating >= 8
        AND m.production_company IS NOT NULL
    GROUP BY m.production_company
    ORDER BY movie_count DESC
    LIMIT 2
)
SELECT
    production_company,
    movie_count,
    RANK() OVER (ORDER BY movie_count DESC) AS prod_comp_rank
FROM MultilingualHitProductionHouses;
-- Q28. Who are the top 3 actresses based on the number of Super Hit movies (Superhit movie: average rating of movie > 8) in 'drama' genre?

-- Note: Consider only superhit movies to calculate the actress average ratings.
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes
-- should act as the tie breaker. If number of votes are same, sort alphabetically by actress name.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	  actress_avg_rating |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.6000		     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/

-- Type your code below:
WITH SuperhitDramaActresses AS (
    SELECT
        n.name AS actress_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(DISTINCT rm.movie_id) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes) AS actress_avg_rating
    FROM names AS n
    JOIN role_mapping AS rm ON n.id = rm.name_id
    JOIN genre AS g ON rm.movie_id = g.movie_id
    JOIN ratings AS r ON rm.movie_id = r.movie_id
    WHERE
        rm.category = 'actress'
        AND g.genre = 'Drama'
        AND r.avg_rating > 8
    GROUP BY n.name
)
SELECT
    actress_name,
    total_votes,
    movie_count,
    ROUND(actress_avg_rating, 4) AS actress_avg_rating,
    RANK() OVER (ORDER BY actress_avg_rating DESC, total_votes DESC, actress_name ASC) AS actress_rank
FROM SuperhitDramaActresses
ORDER BY actress_rank
LIMIT 3;
/* Q29. Get the following details for top 9 directors (based on number of movies)
Director id
Name
Number of movies
Average inter movie duration in days
Average movie ratings
Total votes
Min rating
Max rating
total movie durations

Format:
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
| director_id	|	director_name	|	number_of_movies  |	avg_inter_movie_days |	avg_rating	| total_votes  | min_rating	| max_rating | total_duration |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
|nm1777967		|	A.L. Vijay		|			5		  |	       177			 |	   5.65	    |	1754	   |	3.7		|	6.9		 |		613		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			.			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+

--------------------------------------------------------------------------------------------*/
-- Type you code below:
WITH DirectorMovieStats AS (
    SELECT
        n.id AS director_id,
        n.name AS director_name,
        COUNT(dm.movie_id) AS number_of_movies,
        SUM(r.total_votes) AS total_votes,
        MIN(r.avg_rating) AS min_rating,
        MAX(r.avg_rating) AS max_rating,
        SUM(m.duration) AS total_duration,
        AVG(r.avg_rating) AS avg_rating,
        GROUP_CONCAT(m.date_published ORDER BY m.date_published) AS published_dates
    FROM names AS n
    JOIN director_mapping AS dm ON n.id = dm.name_id
    JOIN movie AS m ON dm.movie_id = m.id
    JOIN ratings AS r ON m.id = r.movie_id
    GROUP BY n.id, n.name
),
DirectorInterMovieDuration AS (
    SELECT
        director_id,
        director_name,
        number_of_movies,
        total_votes,
        min_rating,
        max_rating,
        total_duration,
        avg_rating,
        AVG(DATEDIFF(LEAD(date_published, 1) OVER (PARTITION BY director_id ORDER BY date_published), date_published)) AS avg_inter_movie_days
    FROM (
        SELECT
            n.id AS director_id,
            n.name AS director_name,
            m.date_published
        FROM names AS n
        JOIN director_mapping AS dm ON n.id = dm.name_id
        JOIN movie AS m ON dm.movie_id = m.id
        ORDER BY n.id, m.date_published
    ) AS DirectorDates
    GROUP BY director_id, director_name, number_of_movies, total_votes, min_rating, max_rating, total_duration, avg_rating
)
SELECT
    dms.director_id,
    dms.director_name,
    dms.number_of_movies,
    ROUND(dimd.avg_inter_movie_days, 0) AS avg_inter_movie_days,
    ROUND(dms.avg_rating, 2) AS avg_rating,
    dms.total_votes,
    dms.min_rating,
    dms.max_rating,
    dms.total_duration
FROM DirectorMovieStats AS dms
LEFT JOIN DirectorInterMovieDuration AS dimd ON dms.director_id = dimd.director_id
ORDER BY dms.number_of_movies DESC
LIMIT 9;



