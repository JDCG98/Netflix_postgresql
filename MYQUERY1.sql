-- Netflix Project
DROP TABLE IF EXISTS netflix;

CREATE TABLE netflix 
(
	show_id  VARCHAR(10),
	type  VARCHAR(10),
	title  VARCHAR(150),
	director  VARCHAR(210),
	casts  VARCHAR(1000),
	country  VARCHAR(150),
	date_added  VARCHAR(50),
	release_year  INT,
	rating  VARCHAR(10),
	duration  VARCHAR(50),
	listed_in  VARCHAR(100),
	description VARCHAR(300)

);

SELECT * FROM netflix

--#rows
	
SELECT
	COUNT(*) as total_content
FROM netflix

--different content
	
SELECT
	DISTINCT type
FROM netflix


--Look full database

SELECT *
	FROM netflix
	
--1 Count the number of Movvies vs TV Shows

SELECT
	type,
	COUNT(*) as total_content 
FROM netflix
GROUP BY type

--2 Find the most common rating for movies and TV shows

SELECT
	type,
	rating
FROM netflix

--2.1 ver rating max por categoria type

SELECT 
	type,
	MAX(rating)
FROM netflix
GROUP BY type

-- 2.2 ver cuantos ratings en cada categoria

SELECT 
	type,
	rating ,
	COUNT(*)
FROM netflix
GROUP BY type,rating
ORDER BY TYPE,COUNT DESC


--3 List all movies released in a specific year (ejm 2020)

SELECT * FROM netflix

SELECT *
	FROM netflix
WHERE type = 'Movie' AND release_year = 2020


--4 find the top 5 countries with the most content on netflix

SELECT * FROM netflix

SELECT country,
	COUNT(show_id) as total_content
FROM netflix
GROUP BY country

--
SELECT * 
FROM
(
	SELECT 
		-- country,
		UNNEST(STRING_TO_ARRAY(country, ',')) as country,
		COUNT(*) as total_content
	FROM netflix
	GROUP BY 1
)as t1
WHERE country IS NOT NULL
ORDER BY total_content DESC
LIMIT 5

--identify the longest movie

SELECT * FROM netflix

SELECT title, duration
FROM netflix
ORDER BY duration DESC
 LIMIT 10


-- Find content added in the last 5 years

SELECT * FROM netflix


SELECT * 
FROM netflix
WHERE release_year BETWEEN (
    (SELECT MAX(release_year) FROM netflix) - 4
) AND (
    SELECT MAX(release_year) FROM netflix
);

--si quiero saber el maximo y mini ano released

SELECT MAX(release_year) FROM netflix
SELECT MIN(release_year) FROM netflix


-- Find all the movies/tv shows by director 'Rajiv Chilaka'

SELECT * FROM netflix

SELECT * FROM netflix
WHERE director = 'Rajiv Chilaka'

SELECT * FROM netflix
WHERE director LIKE '%Rajiv Chilaka%'


-- list all TV shows with more than 5 seasons

SELECT * FROM netflix

SELECT * FROM netflix
WHERE duration = 
--nota para solcuionar esto , como neceistamso extarer el numero de seasons usamos lo siguiente ejm
SELECT 
	SPLIT_PART('Apple Banana Cherry', ' ', 1)

--ahora si 

SELECT *, 
       SPLIT_PART(duration, ' ', 1)::integer AS sessions
FROM netflix
WHERE 
    type = 'TV Show' 
    AND SPLIT_PART(duration, ' ', 1)::integer > 5;


-- count the number of content items in each genre
SELECT * FROM netflix

SELECT
	listed_in,
	show_id,
    UNNEST(STRING_TO_ARRAY(listed_in, ',' ))
FROM netflix


SELECT
	UNNEST(STRING_TO_ARRAY(listed_in, ',' )) as genre,
	COUNT(show_id) as total_content
FROM netflix
GROUP BY genre

-- Find each year and the average numbers of content release by India on netflix
--return top 5 year with highest avg content release

SELECT * FROM netflix

SELECT
	UNNEST(STRING_TO_ARRAY(country, ',' )) as countries,
	release_year
FROM netflix

---lasolu
SELECT 
	EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) as year,
	COUNT(*)
FROM netflix 
WHERE country = 'India'
GROUP BY 1

--mi soulcion eficnete
SELECT 
    year,
    countries,
    COUNT(*) as total
FROM (
    SELECT 
        EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) as year,
        UNNEST(STRING_TO_ARRAY(country, ',')) as countries
    FROM netflix
) sub
WHERE TRIM(countries) = 'India'
GROUP BY year, countries
ORDER BY year;

-- list all movies that are documentaries

SELECT * FROM netflix

SELECT 
    type,
    COUNT(*) as total_movies_documentaries
FROM (
    SELECT 
        type,
        TRIM(UNNEST(STRING_TO_ARRAY(listed_in, ','))) as category
    FROM netflix
) sub
WHERE category = 'Documentaries' AND type = 'Movie'
GROUP BY type


--Find all content without a director

SELECT * FROM netflix
WHERE director IS NULL

--Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT 
    type,
    COUNT(*) as total_movies_Salman_Khan
FROM (
    SELECT 
        type,
        TRIM(UNNEST(STRING_TO_ARRAY(casts, ','))) as casts
    FROM netflix
) sub
WHERE casts = 'Salman Khan' AND type = 'Movie'
GROUP BY type

--la del man
SELECT * FROM netflix
WHERE
	casts ILIKE '%Salman Khan%'
	AND
	release_year > EXTRACT(YEAR FROM CURRENT_DATE) -10


--Find the top 10 actors who appeared in the highest number of movies produced in India

SELECT
UNNEST(STRING_TO_ARRAY(casts, ',')) as actors,
COUNT(*) as total_content
FROM netflix
WHERE country ILIKE '%india'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10


--Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
--the description field. Label content containing these keywords as 'Bad' and all other 
--content as 'Good'. Count how many items fall into each category.

SELECT * FROM
netflix


WITH new_table
AS
(
SELECT
*,
	CASE
	WHEN
		description ILIKE '%kill%' OR
		description ILIKE '%violence%' THEN 'Bad_Content'
		ELSE 'God Content'
	END category
FROM netflix 
)
SELECT
	category,
	COUNT(*) as total_content
FROM new_table
GROUP BY 1


