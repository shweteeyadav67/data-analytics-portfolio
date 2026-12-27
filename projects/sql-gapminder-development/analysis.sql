-- Q01 | PERSPECTIVE 1: Health and Life Expectancy | EASY
-- Question: List the first 20 country-year records with life expectancy.
-- Concept: Basic SELECT
SELECT TOP (20) id, country, continent, year, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY id;

-- Q02 | PERSPECTIVE 1: Health and Life Expectancy | EASY
-- Question: Which observations have life expectancy below 50 years?
-- Concept: Basic WHERE
SELECT country, continent, year, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
WHERE life_expectancy < 50
ORDER BY life_expectancy, year, country;

-- Q03 | PERSPECTIVE 1: Health and Life Expectancy | EASY
-- Question: Which countries had life expectancy above 75 years in 2007?
-- Concept: Basic WHERE
SELECT country, continent, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007 AND life_expectancy > 75
ORDER BY life_expectancy DESC, country;

-- Q04 | PERSPECTIVE 1: Health and Life Expectancy | EASY
-- Question: Which observation years are present in the 500-row dataset?
-- Concept: DISTINCT / ORDER BY
SELECT DISTINCT year
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY year;

-- Q05 | PERSPECTIVE 1: Health and Life Expectancy | EASY
-- Question: Which 20 observations have the highest life expectancy in the dataset?
-- Concept: ORDER BY
SELECT TOP (20) country, continent, year, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY life_expectancy DESC, country, year;

-- Q06 | PERSPECTIVE 1: Health and Life Expectancy | MEDIUM
-- Question: What is the average life expectancy for each continent?
-- Concept: GROUP BY / Aggregation
SELECT continent, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
ORDER BY avg_life_expectancy DESC;

-- Q07 | PERSPECTIVE 1: Health and Life Expectancy | MEDIUM
-- Question: How did average life expectancy change across the ten observation years?
-- Concept: GROUP BY / Aggregation
SELECT year, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY year
ORDER BY year;

-- Q08 | PERSPECTIVE 1: Health and Life Expectancy | MEDIUM
-- Question: What was average life expectancy by continent in 2007?
-- Concept: GROUP BY / Aggregation
SELECT continent, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy_2007
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY continent
ORDER BY avg_life_expectancy_2007 DESC;

-- Q09 | PERSPECTIVE 1: Health and Life Expectancy | MEDIUM
-- Question: Which countries had an average life expectancy below 55 years across the sampled period?
-- Concept: GROUP BY / HAVING
SELECT country, continent, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY country, continent
HAVING AVG(life_expectancy) < 55
ORDER BY avg_life_expectancy, country;

-- Q10 | PERSPECTIVE 1: Health and Life Expectancy | MEDIUM
-- Question: How many observations fall into low, middle, and high life-expectancy bands?
-- Concept: GROUP BY / CASE
SELECT
    CASE
        WHEN life_expectancy < 55 THEN 'Low life expectancy'
        WHEN life_expectancy < 70 THEN 'Middle life expectancy'
        ELSE 'High life expectancy'
    END AS life_expectancy_band,
    COUNT(*) AS observation_count
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY CASE
        WHEN life_expectancy < 55 THEN 'Low life expectancy'
        WHEN life_expectancy < 70 THEN 'Middle life expectancy'
        ELSE 'High life expectancy'
    END
ORDER BY observation_count DESC;

-- Q11 | PERSPECTIVE 1: Health and Life Expectancy | DIFFICULT
-- Question: Rank the 50 countries by life expectancy in 2007.
-- Concept: Window Function
SELECT country, continent, life_expectancy,
       RANK() OVER (ORDER BY life_expectancy DESC) AS life_expectancy_rank
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY life_expectancy_rank, country;

-- Q12 | PERSPECTIVE 1: Health and Life Expectancy | DIFFICULT
-- Question: Show the change in life expectancy from the previous observation for each country.
-- Concept: Window Function
SELECT country, continent, year, life_expectancy,
       LAG(life_expectancy) OVER (PARTITION BY country ORDER BY year) AS previous_life_expectancy,
       ROUND(life_expectancy - LAG(life_expectancy) OVER (PARTITION BY country ORDER BY year), 3) AS change_from_previous
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY country, year;

-- Q13 | PERSPECTIVE 1: Health and Life Expectancy | DIFFICULT
-- Question: Which countries were below the global sample average life expectancy in 2007?
-- Concept: CTE
WITH global_2007 AS (
    SELECT AVG(life_expectancy) AS global_avg_life_expectancy
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
)
SELECT d.country, d.continent, d.life_expectancy,
       ROUND(g.global_avg_life_expectancy, 2) AS global_avg_life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500 d
CROSS JOIN global_2007 g
WHERE d.year = 2007
  AND d.life_expectancy < g.global_avg_life_expectancy
ORDER BY d.life_expectancy, d.country;

GO

-- Q14 | PERSPECTIVE 1: Health and Life Expectancy | DIFFICULT
-- Question: Use the development-profile view to compare life-expectancy bands by continent.
-- Concept: VIEW
CREATE OR ALTER VIEW dbo.vw_development_profile_500 AS
SELECT
    id,
    country,
    continent,
    year,
    life_expectancy,
    population,
    gdp_per_capita,
    iso_alpha,
    iso_num,
    CASE
        WHEN life_expectancy < 55 THEN 'Low life expectancy'
        WHEN life_expectancy < 70 THEN 'Middle life expectancy'
        ELSE 'High life expectancy'
    END AS life_expectancy_band,
    CASE
        WHEN gdp_per_capita < 3000 THEN 'Low income per person'
        WHEN gdp_per_capita < 12000 THEN 'Middle income per person'
        ELSE 'High income per person'
    END AS income_band,
    CASE
        WHEN population < 5000000 THEN 'Small population'
        WHEN population < 25000000 THEN 'Medium population'
        ELSE 'Large population'
    END AS population_band
FROM dbo.ShwetaYadav_Global_Development_500;
GO

SELECT continent, life_expectancy_band, COUNT(*) AS observation_count
FROM dbo.vw_development_profile_500
GROUP BY continent, life_expectancy_band
ORDER BY continent, observation_count DESC, life_expectancy_band;

-- Q15 | PERSPECTIVE 1: Health and Life Expectancy | DIFFICULT
-- Question: Calculate a three-observation moving average of life expectancy for each country.
-- Concept: Window Function
SELECT country, year, life_expectancy,
       ROUND(AVG(life_expectancy) OVER (
           PARTITION BY country ORDER BY year
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3_observations
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY country, year;

-- Q16 | PERSPECTIVE 2: Economic Prosperity and Development | EASY
-- Question: Which 2007 country records had GDP per capita above 20,000?
-- Concept: Basic WHERE
SELECT country, continent, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007 AND gdp_per_capita > 20000
ORDER BY gdp_per_capita DESC, country;

-- Q17 | PERSPECTIVE 2: Economic Prosperity and Development | EASY
-- Question: Which observations had GDP per capita below 1,000?
-- Concept: Basic WHERE
SELECT country, continent, year, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE gdp_per_capita < 1000
ORDER BY gdp_per_capita, year, country;

-- Q18 | PERSPECTIVE 2: Economic Prosperity and Development | EASY
-- Question: Which 20 observations have the highest GDP per capita?
-- Concept: ORDER BY
SELECT TOP (20) country, continent, year, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY gdp_per_capita DESC, country, year;

-- Q19 | PERSPECTIVE 2: Economic Prosperity and Development | EASY
-- Question: Which European countries had GDP per capita above 25,000 in 2007?
-- Concept: Basic WHERE
SELECT country, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE continent = 'Europe'
  AND year = 2007
  AND gdp_per_capita > 25000
ORDER BY gdp_per_capita DESC, country;

-- Q20 | PERSPECTIVE 2: Economic Prosperity and Development | EASY
-- Question: Which 2007 records had GDP per capita between 5,000 and 15,000?
-- Concept: Basic WHERE
SELECT country, continent, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND gdp_per_capita BETWEEN 5000 AND 15000
ORDER BY gdp_per_capita DESC, country;

-- Q21 | PERSPECTIVE 2: Economic Prosperity and Development | MEDIUM
-- Question: What is the average GDP per capita for each continent?
-- Concept: GROUP BY / Aggregation
SELECT continent, ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
ORDER BY avg_gdp_per_capita DESC;

-- Q22 | PERSPECTIVE 2: Economic Prosperity and Development | MEDIUM
-- Question: How did average GDP per capita change over the ten observation years?
-- Concept: GROUP BY / Aggregation
SELECT year, ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY year
ORDER BY year;

-- Q23 | PERSPECTIVE 2: Economic Prosperity and Development | MEDIUM
-- Question: What are the minimum and maximum GDP-per-capita values for each continent?
-- Concept: GROUP BY / Aggregation
SELECT continent,
       ROUND(MIN(gdp_per_capita), 2) AS min_gdp_per_capita,
       ROUND(MAX(gdp_per_capita), 2) AS max_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
ORDER BY max_gdp_per_capita DESC;

-- Q24 | PERSPECTIVE 2: Economic Prosperity and Development | MEDIUM
-- Question: Which continents had average GDP per capita above 5,000 across the sampled period?
-- Concept: GROUP BY / HAVING
SELECT continent, ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
HAVING AVG(gdp_per_capita) > 5000
ORDER BY avg_gdp_per_capita DESC;

-- Q25 | PERSPECTIVE 2: Economic Prosperity and Development | MEDIUM
-- Question: Which countries had average GDP per capita above the overall dataset average?
-- Concept: Subquery / Aggregation
SELECT country, continent, ROUND(AVG(gdp_per_capita), 2) AS country_avg_gdp
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY country, continent
HAVING AVG(gdp_per_capita) > (
    SELECT AVG(gdp_per_capita) FROM dbo.ShwetaYadav_Global_Development_500
)
ORDER BY country_avg_gdp DESC, country;

-- Q26 | PERSPECTIVE 2: Economic Prosperity and Development | DIFFICULT
-- Question: Rank countries by 2007 GDP per capita within each continent.
-- Concept: Window Function
SELECT continent, country, gdp_per_capita,
       RANK() OVER (PARTITION BY continent ORDER BY gdp_per_capita DESC) AS continent_gdp_rank
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY continent, continent_gdp_rank, country;

-- Q27 | PERSPECTIVE 2: Economic Prosperity and Development | DIFFICULT
-- Question: Which countries recorded the largest GDP-per-capita increase from 1962 to 2007?
-- Concept: CTE
WITH country_gdp AS (
    SELECT country, continent,
           MAX(CASE WHEN year = 1962 THEN gdp_per_capita END) AS gdp_1962,
           MAX(CASE WHEN year = 2007 THEN gdp_per_capita END) AS gdp_2007
    FROM dbo.ShwetaYadav_Global_Development_500
    GROUP BY country, continent
)
SELECT country, continent, gdp_1962, gdp_2007,
       ROUND(gdp_2007 - gdp_1962, 2) AS gdp_increase
FROM country_gdp
ORDER BY gdp_increase DESC, country;

GO

-- Q28 | PERSPECTIVE 2: Economic Prosperity and Development | DIFFICULT
-- Question: Use the continent-year summary view to identify the highest-GDP continent in each year.
-- Concept: VIEW / Window Function
CREATE OR ALTER VIEW dbo.vw_continent_year_summary_500 AS
SELECT
    continent,
    year,
    COUNT(DISTINCT country) AS country_count,
    ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy,
    ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita,
    SUM(population) AS total_population
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent, year;
GO

WITH ranked AS (
    SELECT continent, year, avg_gdp_per_capita,
           RANK() OVER (PARTITION BY year ORDER BY avg_gdp_per_capita DESC) AS gdp_rank
    FROM dbo.vw_continent_year_summary_500
)
SELECT year, continent, avg_gdp_per_capita
FROM ranked
WHERE gdp_rank = 1
ORDER BY year, continent;

-- Q29 | PERSPECTIVE 2: Economic Prosperity and Development | DIFFICULT
-- Question: Calculate each country's change in GDP per capita from the previous observation.
-- Concept: Window Function
SELECT country, year, gdp_per_capita,
       LAG(gdp_per_capita) OVER (PARTITION BY country ORDER BY year) AS previous_gdp_per_capita,
       ROUND(gdp_per_capita - LAG(gdp_per_capita) OVER (PARTITION BY country ORDER BY year), 2) AS gdp_change
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY country, year;

-- Q30 | PERSPECTIVE 2: Economic Prosperity and Development | DIFFICULT
-- Question: Divide countries into 2007 GDP-per-capita quartiles.
-- Concept: Window Function
SELECT country, continent, gdp_per_capita,
       NTILE(4) OVER (ORDER BY gdp_per_capita DESC) AS gdp_quartile
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY gdp_quartile, gdp_per_capita DESC, country;

-- Q31 | PERSPECTIVE 3: Population Scale and Growth | EASY
-- Question: Which countries had populations above 50 million in 2007?
-- Concept: Basic WHERE
SELECT country, continent, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007 AND population > 50000000
ORDER BY population DESC, country;

-- Q32 | PERSPECTIVE 3: Population Scale and Growth | EASY
-- Question: Which observations had populations below one million?
-- Concept: Basic WHERE
SELECT country, continent, year, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE population < 1000000
ORDER BY population, year, country;

-- Q33 | PERSPECTIVE 3: Population Scale and Growth | EASY
-- Question: Which 20 countries had the largest populations in 2007?
-- Concept: ORDER BY
SELECT TOP (20) country, continent, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY population DESC, country;

-- Q34 | PERSPECTIVE 3: Population Scale and Growth | EASY
-- Question: Which countries had populations between 5 million and 20 million in 2007?
-- Concept: Basic WHERE
SELECT country, continent, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND population BETWEEN 5000000 AND 20000000
ORDER BY population DESC, country;

-- Q35 | PERSPECTIVE 3: Population Scale and Growth | EASY
-- Question: What were the 2007 population records for Asian countries?
-- Concept: Basic WHERE
SELECT country, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE continent = 'Asia' AND year = 2007
ORDER BY population DESC, country;

-- Q36 | PERSPECTIVE 3: Population Scale and Growth | MEDIUM
-- Question: What was the total sampled population of each continent in 2007?
-- Concept: GROUP BY / Aggregation
SELECT continent, SUM(population) AS total_population_2007
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY continent
ORDER BY total_population_2007 DESC;

-- Q37 | PERSPECTIVE 3: Population Scale and Growth | MEDIUM
-- Question: What is the average country population for each continent across the sampled period?
-- Concept: GROUP BY / Aggregation
SELECT continent, ROUND(AVG(CAST(population AS FLOAT)), 0) AS avg_population
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
ORDER BY avg_population DESC;

-- Q38 | PERSPECTIVE 3: Population Scale and Growth | MEDIUM
-- Question: How did each country's population change between 1962 and 2007?
-- Concept: JOIN
SELECT a.country, a.continent,
       a.population AS population_1962,
       b.population AS population_2007,
       b.population - a.population AS population_change
FROM dbo.ShwetaYadav_Global_Development_500 a
INNER JOIN dbo.ShwetaYadav_Global_Development_500 b
    ON a.country = b.country
   AND a.year = 1962
   AND b.year = 2007
ORDER BY population_change DESC, a.country;

-- Q39 | PERSPECTIVE 3: Population Scale and Growth | MEDIUM
-- Question: Which continents had a sampled 2007 population above 100 million?
-- Concept: GROUP BY / HAVING
SELECT continent, SUM(population) AS total_population_2007
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY continent
HAVING SUM(population) > 100000000
ORDER BY total_population_2007 DESC;

-- Q40 | PERSPECTIVE 3: Population Scale and Growth | MEDIUM
-- Question: How many 2007 countries fall into small, medium, and large population bands?
-- Concept: GROUP BY / CASE
SELECT
    CASE
        WHEN population < 5000000 THEN 'Small population'
        WHEN population < 25000000 THEN 'Medium population'
        ELSE 'Large population'
    END AS population_band,
    COUNT(*) AS country_count
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY CASE
        WHEN population < 5000000 THEN 'Small population'
        WHEN population < 25000000 THEN 'Medium population'
        ELSE 'Large population'
    END
ORDER BY country_count DESC;

-- Q41 | PERSPECTIVE 3: Population Scale and Growth | DIFFICULT
-- Question: Rank 2007 country populations within each continent.
-- Concept: Window Function
SELECT continent, country, population,
       RANK() OVER (PARTITION BY continent ORDER BY population DESC) AS population_rank
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY continent, population_rank, country;

-- Q42 | PERSPECTIVE 3: Population Scale and Growth | DIFFICULT
-- Question: Which countries had the highest percentage population growth from 1962 to 2007?
-- Concept: CTE
WITH population_change AS (
    SELECT country, continent,
           MAX(CASE WHEN year = 1962 THEN population END) AS population_1962,
           MAX(CASE WHEN year = 2007 THEN population END) AS population_2007
    FROM dbo.ShwetaYadav_Global_Development_500
    GROUP BY country, continent
)
SELECT country, continent, population_1962, population_2007,
       ROUND((population_2007 - population_1962) * 100.0 / NULLIF(population_1962, 0), 2) AS population_growth_pct
FROM population_change
ORDER BY population_growth_pct DESC, country;

-- Q43 | PERSPECTIVE 3: Population Scale and Growth | DIFFICULT
-- Question: Calculate the change in population from each country's previous observation.
-- Concept: Window Function
SELECT country, year, population,
       LAG(population) OVER (PARTITION BY country ORDER BY year) AS previous_population,
       population - LAG(population) OVER (PARTITION BY country ORDER BY year) AS population_change
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY country, year;

-- Q44 | PERSPECTIVE 3: Population Scale and Growth | DIFFICULT
-- Question: What share of each continent's 2007 sampled population belongs to each country?
-- Concept: Window Function
SELECT continent, country, population,
       ROUND(population * 100.0 / SUM(population) OVER (PARTITION BY continent), 2) AS continent_population_share_pct
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY continent, continent_population_share_pct DESC, country;

GO

-- Q45 | PERSPECTIVE 3: Population Scale and Growth | DIFFICULT
-- Question: Use the country-progress view to identify the largest absolute population increases.
-- Concept: VIEW
CREATE OR ALTER VIEW dbo.vw_country_progress_500 AS
SELECT
    country,
    continent,
    MAX(CASE WHEN year = 1962 THEN life_expectancy END) AS life_exp_1962,
    MAX(CASE WHEN year = 2007 THEN life_expectancy END) AS life_exp_2007,
    MAX(CASE WHEN year = 1962 THEN gdp_per_capita END) AS gdp_1962,
    MAX(CASE WHEN year = 2007 THEN gdp_per_capita END) AS gdp_2007,
    MAX(CASE WHEN year = 1962 THEN population END) AS population_1962,
    MAX(CASE WHEN year = 2007 THEN population END) AS population_2007,
    ROUND(MAX(CASE WHEN year = 2007 THEN life_expectancy END)
        - MAX(CASE WHEN year = 1962 THEN life_expectancy END), 3) AS life_exp_change,
    ROUND(MAX(CASE WHEN year = 2007 THEN gdp_per_capita END)
        - MAX(CASE WHEN year = 1962 THEN gdp_per_capita END), 2) AS gdp_change,
    MAX(CASE WHEN year = 2007 THEN population END)
        - MAX(CASE WHEN year = 1962 THEN population END) AS population_change
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY country, continent;
GO

SELECT TOP (20) country, continent, population_1962, population_2007, population_change
FROM dbo.vw_country_progress_500
ORDER BY population_change DESC, country;

-- Q46 | PERSPECTIVE 4: Regional Inequality and Country Comparison | EASY
-- Question: Show the 2007 development records for African countries.
-- Concept: Basic WHERE
SELECT country, life_expectancy, population, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE continent = 'Africa' AND year = 2007
ORDER BY country;

-- Q47 | PERSPECTIVE 4: Regional Inequality and Country Comparison | EASY
-- Question: Which countries in the Americas had life expectancy below 70 years in 2007?
-- Concept: Basic WHERE
SELECT country, life_expectancy, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE continent = 'Americas'
  AND year = 2007
  AND life_expectancy < 70
ORDER BY life_expectancy, country;

-- Q48 | PERSPECTIVE 4: Regional Inequality and Country Comparison | EASY
-- Question: List country names with their continent and ISO codes.
-- Concept: Basic SELECT
SELECT DISTINCT country, continent, iso_alpha, iso_num
FROM dbo.ShwetaYadav_Global_Development_500
ORDER BY continent, country;

-- Q49 | PERSPECTIVE 4: Regional Inequality and Country Comparison | EASY
-- Question: Which 2007 countries had GDP per capita above 10,000 but life expectancy below 75 years?
-- Concept: Basic WHERE
SELECT country, continent, life_expectancy, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND gdp_per_capita > 10000
  AND life_expectancy < 75
ORDER BY gdp_per_capita DESC, country;

-- Q50 | PERSPECTIVE 4: Regional Inequality and Country Comparison | EASY
-- Question: Which sampled country names begin with the letter B?
-- Concept: LIKE Filter
SELECT DISTINCT country, continent
FROM dbo.ShwetaYadav_Global_Development_500
WHERE country LIKE 'B%'
ORDER BY country;

-- Q51 | PERSPECTIVE 4: Regional Inequality and Country Comparison | MEDIUM
-- Question: What were the average 2007 life expectancy and GDP per capita values for each continent?
-- Concept: GROUP BY / Aggregation
SELECT continent,
       ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy,
       ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY continent
ORDER BY avg_life_expectancy DESC;

-- Q52 | PERSPECTIVE 4: Regional Inequality and Country Comparison | MEDIUM
-- Question: How did Africa and Europe compare on average life expectancy and GDP per capita in 2007?
-- Concept: GROUP BY / Aggregation
SELECT continent,
       ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy,
       ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND continent IN ('Africa', 'Europe')
GROUP BY continent
ORDER BY continent;

-- Q53 | PERSPECTIVE 4: Regional Inequality and Country Comparison | MEDIUM
-- Question: How many sampled countries are represented in each continent?
-- Concept: GROUP BY / Aggregation
SELECT continent, COUNT(DISTINCT country) AS country_count
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent
ORDER BY country_count DESC, continent;

-- Q54 | PERSPECTIVE 4: Regional Inequality and Country Comparison | MEDIUM
-- Question: Which continent-year combinations had average life expectancy below 65 and average GDP per capita below 8,000?
-- Concept: GROUP BY / HAVING
SELECT continent, year,
       ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy,
       ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY continent, year
HAVING AVG(life_expectancy) < 65
   AND AVG(gdp_per_capita) < 8000
ORDER BY year, avg_life_expectancy, continent;

-- Q55 | PERSPECTIVE 4: Regional Inequality and Country Comparison | MEDIUM
-- Question: Compare each country's life expectancy in 1962 with its value in 2007.
-- Concept: JOIN
SELECT a.country, a.continent,
       a.life_expectancy AS life_exp_1962,
       b.life_expectancy AS life_exp_2007,
       ROUND(b.life_expectancy - a.life_expectancy, 3) AS life_exp_change
FROM dbo.ShwetaYadav_Global_Development_500 a
INNER JOIN dbo.ShwetaYadav_Global_Development_500 b
    ON a.country = b.country
   AND a.year = 1962
   AND b.year = 2007
ORDER BY life_exp_change DESC, a.country;

-- Q56 | PERSPECTIVE 4: Regional Inequality and Country Comparison | DIFFICULT
-- Question: Rank continents by average life expectancy in 2007.
-- Concept: Window Function
WITH continent_health AS (
    SELECT continent, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
    GROUP BY continent
)
SELECT continent, avg_life_expectancy,
       RANK() OVER (ORDER BY avg_life_expectancy DESC) AS continent_rank
FROM continent_health
ORDER BY continent_rank, continent;

-- Q57 | PERSPECTIVE 4: Regional Inequality and Country Comparison | DIFFICULT
-- Question: What was the 2007 life-expectancy gap between the highest and lowest country in each continent?
-- Concept: CTE
WITH continent_range AS (
    SELECT continent,
           MIN(life_expectancy) AS min_life_expectancy,
           MAX(life_expectancy) AS max_life_expectancy
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
    GROUP BY continent
)
SELECT continent, min_life_expectancy, max_life_expectancy,
       ROUND(max_life_expectancy - min_life_expectancy, 3) AS life_expectancy_gap
FROM continent_range
ORDER BY life_expectancy_gap DESC, continent;

-- Q58 | PERSPECTIVE 4: Regional Inequality and Country Comparison | DIFFICULT
-- Question: Rank 2007 countries within each continent using a combined health-and-income score.
-- Concept: Window Function
WITH scored AS (
    SELECT country, continent, life_expectancy, gdp_per_capita,
           (life_expectancy / 80.0) + (gdp_per_capita / 30000.0) AS combined_score
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
)
SELECT country, continent, life_expectancy, gdp_per_capita,
       ROUND(combined_score, 3) AS combined_score,
       RANK() OVER (PARTITION BY continent ORDER BY combined_score DESC) AS continent_combined_rank
FROM scored
ORDER BY continent, continent_combined_rank, country;

-- Q59 | PERSPECTIVE 4: Regional Inequality and Country Comparison | DIFFICULT
-- Question: Using the continent summary view, compare each continent's 1962 and 2007 averages.
-- Concept: VIEW / JOIN
SELECT a.continent,
       a.avg_life_expectancy AS life_exp_1962,
       b.avg_life_expectancy AS life_exp_2007,
       ROUND(b.avg_life_expectancy - a.avg_life_expectancy, 2) AS life_exp_change,
       a.avg_gdp_per_capita AS gdp_1962,
       b.avg_gdp_per_capita AS gdp_2007,
       ROUND(b.avg_gdp_per_capita - a.avg_gdp_per_capita, 2) AS gdp_change
FROM dbo.vw_continent_year_summary_500 a
INNER JOIN dbo.vw_continent_year_summary_500 b
    ON a.continent = b.continent
   AND a.year = 1962
   AND b.year = 2007
ORDER BY life_exp_change DESC, a.continent;

-- Q60 | PERSPECTIVE 4: Regional Inequality and Country Comparison | DIFFICULT
-- Question: Which 2007 countries had above-continent-average GDP per capita but below-continent-average life expectancy?
-- Concept: CTE / Window Function
WITH benchmarked AS (
    SELECT country, continent, life_expectancy, gdp_per_capita,
           AVG(life_expectancy) OVER (PARTITION BY continent) AS continent_avg_life,
           AVG(gdp_per_capita) OVER (PARTITION BY continent) AS continent_avg_gdp
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
)
SELECT country, continent, life_expectancy, ROUND(continent_avg_life, 2) AS continent_avg_life,
       gdp_per_capita, ROUND(continent_avg_gdp, 2) AS continent_avg_gdp
FROM benchmarked
WHERE gdp_per_capita > continent_avg_gdp
  AND life_expectancy < continent_avg_life
ORDER BY continent, gdp_per_capita DESC, country;

-- Q61 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | EASY
-- Question: Show all records from the first observation year, 1962.
-- Concept: Basic WHERE
SELECT country, continent, life_expectancy, population, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 1962
ORDER BY continent, country;

-- Q62 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | EASY
-- Question: Show all records from the final observation year, 2007.
-- Concept: Basic WHERE
SELECT country, continent, life_expectancy, population, gdp_per_capita
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY continent, country;

-- Q63 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | EASY
-- Question: Which 2007 countries had both life expectancy below 60 and GDP per capita below 3,000?
-- Concept: Basic WHERE
SELECT country, continent, life_expectancy, gdp_per_capita, population
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND life_expectancy < 60
  AND gdp_per_capita < 3000
ORDER BY life_expectancy, gdp_per_capita, country;

-- Q64 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | EASY
-- Question: Which 2007 countries had GDP per capita below 3,000 and populations above 20 million?
-- Concept: Basic WHERE
SELECT country, continent, population, gdp_per_capita, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND gdp_per_capita < 3000
  AND population > 20000000
ORDER BY population DESC, country;

-- Q65 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | EASY
-- Question: Which 2007 countries had GDP per capita above 10,000 but life expectancy below 70?
-- Concept: Basic WHERE
SELECT country, continent, gdp_per_capita, life_expectancy
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
  AND gdp_per_capita > 10000
  AND life_expectancy < 70
ORDER BY gdp_per_capita DESC, country;

-- Q66 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | MEDIUM
-- Question: What is the overall development trend by year for life expectancy, GDP per capita, and population?
-- Concept: GROUP BY / Aggregation
SELECT year,
       ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy,
       ROUND(AVG(gdp_per_capita), 2) AS avg_gdp_per_capita,
       SUM(population) AS total_population
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY year
ORDER BY year;

-- Q67 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | MEDIUM
-- Question: How many 2007 countries in each continent meet the high-priority health-and-income condition?
-- Concept: GROUP BY / CASE
SELECT continent,
       SUM(CASE WHEN life_expectancy < 60 AND gdp_per_capita < 3000 THEN 1 ELSE 0 END) AS high_priority_countries,
       COUNT(*) AS sampled_countries
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
GROUP BY continent
ORDER BY high_priority_countries DESC, continent;

-- Q68 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | MEDIUM
-- Question: How much did life expectancy improve for each country from 1962 to 2007?
-- Concept: JOIN
SELECT a.country, a.continent, a.life_expectancy AS life_exp_1962, b.life_expectancy AS life_exp_2007,
       ROUND(b.life_expectancy - a.life_expectancy, 3) AS improvement_years
FROM dbo.ShwetaYadav_Global_Development_500 a
INNER JOIN dbo.ShwetaYadav_Global_Development_500 b
    ON a.country = b.country
   AND a.year = 1962
   AND b.year = 2007
ORDER BY improvement_years DESC, a.country;

-- Q69 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | MEDIUM
-- Question: What were the minimum, maximum, and overall change in life expectancy for each country?
-- Concept: GROUP BY / Aggregation
SELECT country, continent,
       MIN(life_expectancy) AS min_life_expectancy,
       MAX(life_expectancy) AS max_life_expectancy,
       ROUND(MAX(life_expectancy) - MIN(life_expectancy), 3) AS observed_range
FROM dbo.ShwetaYadav_Global_Development_500
GROUP BY country, continent
ORDER BY observed_range DESC, country;

-- Q70 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | MEDIUM
-- Question: Classify each 2007 country into a development-priority band.
-- Concept: CASE Expression
SELECT country, continent, life_expectancy, gdp_per_capita, population,
       CASE
           WHEN life_expectancy < 60 AND gdp_per_capita < 3000 THEN 'High development priority'
           WHEN life_expectancy < 70 OR gdp_per_capita < 10000 THEN 'Medium development priority'
           ELSE 'Lower development priority'
       END AS priority_band
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007
ORDER BY CASE
           WHEN life_expectancy < 60 AND gdp_per_capita < 3000 THEN 1
           WHEN life_expectancy < 70 OR gdp_per_capita < 10000 THEN 2
           ELSE 3
         END, country;

-- Q71 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | DIFFICULT
-- Question: Rank countries by improvement in life expectancy using the country-progress view.
-- Concept: VIEW / Window Function
SELECT country, continent, life_exp_1962, life_exp_2007, life_exp_change,
       RANK() OVER (ORDER BY life_exp_change DESC) AS improvement_rank
FROM dbo.vw_country_progress_500
ORDER BY improvement_rank, country;

-- Q72 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | DIFFICULT
-- Question: Create a 2007 development-priority score and rank the countries requiring the most attention.
-- Concept: CTE / Window Function
WITH scored AS (
    SELECT country, continent, life_expectancy, gdp_per_capita, population,
           (CASE WHEN life_expectancy < 60 THEN 3 WHEN life_expectancy < 70 THEN 2 ELSE 1 END +
            CASE WHEN gdp_per_capita < 3000 THEN 3 WHEN gdp_per_capita < 10000 THEN 2 ELSE 1 END +
            CASE WHEN population > 50000000 THEN 2 WHEN population > 20000000 THEN 1 ELSE 0 END) AS priority_score
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
)
SELECT country, continent, life_expectancy, gdp_per_capita, population, priority_score,
       RANK() OVER (ORDER BY priority_score DESC, life_expectancy, gdp_per_capita) AS priority_rank
FROM scored
ORDER BY priority_rank, country;

GO

-- Q73 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | DIFFICULT
-- Question: Divide 2007 countries into four development-vulnerability quartiles using the priority score.
-- Concept: Window Function
CREATE OR ALTER VIEW dbo.vw_priority_2007_500 AS
SELECT
    id,
    country,
    continent,
    year,
    life_expectancy,
    population,
    gdp_per_capita,
    iso_alpha,
    (CASE WHEN life_expectancy < 60 THEN 3 WHEN life_expectancy < 70 THEN 2 ELSE 1 END
     + CASE WHEN gdp_per_capita < 3000 THEN 3 WHEN gdp_per_capita < 10000 THEN 2 ELSE 1 END
     + CASE WHEN population > 50000000 THEN 2 WHEN population > 20000000 THEN 1 ELSE 0 END) AS priority_score,
    CASE
        WHEN life_expectancy < 60 AND gdp_per_capita < 3000 THEN 'High development priority'
        WHEN life_expectancy < 70 OR gdp_per_capita < 10000 THEN 'Medium development priority'
        ELSE 'Lower development priority'
    END AS priority_band
FROM dbo.ShwetaYadav_Global_Development_500
WHERE year = 2007;
GO

SELECT country, continent, life_expectancy, gdp_per_capita, population, priority_score,
       NTILE(4) OVER (ORDER BY priority_score DESC, life_expectancy, gdp_per_capita) AS vulnerability_quartile
FROM dbo.vw_priority_2007_500
ORDER BY vulnerability_quartile, priority_score DESC, country;

-- Q74 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | DIFFICULT
-- Question: Calculate a three-period moving average of global sample life expectancy by year.
-- Concept: Window Function
WITH yearly AS (
    SELECT year, ROUND(AVG(life_expectancy), 2) AS avg_life_expectancy
    FROM dbo.ShwetaYadav_Global_Development_500
    GROUP BY year
)
SELECT year, avg_life_expectancy,
       ROUND(AVG(avg_life_expectancy) OVER (
           ORDER BY year ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3_periods
FROM yearly
ORDER BY year;

-- Q75 | PERSPECTIVE 5: Long-Term Progress and Development Priorities | DIFFICULT
-- Question: Create a final 2007 priority list using GDP, life-expectancy, and population rankings together.
-- Concept: CTE / Window Function
WITH ranked AS (
    SELECT country, continent, life_expectancy, gdp_per_capita, population,
           NTILE(4) OVER (ORDER BY gdp_per_capita ASC) AS low_gdp_quartile,
           NTILE(4) OVER (ORDER BY life_expectancy ASC) AS low_life_quartile,
           NTILE(2) OVER (ORDER BY population DESC) AS population_half
    FROM dbo.ShwetaYadav_Global_Development_500
    WHERE year = 2007
), candidates AS (
    SELECT country, continent, life_expectancy, gdp_per_capita, population,
           low_gdp_quartile, low_life_quartile, population_half,
           CASE WHEN low_gdp_quartile = 1 AND low_life_quartile = 1 AND population_half = 1 THEN 1 ELSE 0 END AS highest_priority_flag
    FROM ranked
)
SELECT country, continent, life_expectancy, gdp_per_capita, population,
       low_gdp_quartile, low_life_quartile, population_half, highest_priority_flag,
       RANK() OVER (ORDER BY highest_priority_flag DESC, life_expectancy, gdp_per_capita, population DESC) AS final_priority_rank
FROM candidates
ORDER BY final_priority_rank, country;
