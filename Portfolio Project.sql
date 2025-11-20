SELECT *
FROM coviddeaths
ORDER BY 3,4;

-- SELECT *
-- FROM covidvaccinations
-- ORDER BY 3,4;

-- select data we are going to be using

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM coviddeaths
ORDER BY 1,2; 

-- Looking at total cases vs total deaths
--  shows likelyhood of dying if you contract covid in your country

SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM coviddeaths
WHERE Location like '%states%'
ORDER BY Location, total_cases; 

-- looking at total cases vs population
-- shows what percentage of the population has gotten covid 

SELECT Location, date, population, total_cases, 
(total_cases/population)*100 AS PercentPopulationInfected
FROM coviddeaths
WHERE Location like '%Botswana%'
ORDER BY Location, total_cases;


-- looking at countries with highest infection rate compared to population

SELECT Location, population, MAX(total_cases) AS HighestInfectionCount, 
MAX((total_cases/population))*100 AS PercentagePopulationInfected
FROM coviddeaths
-- WHERE Location like '%states%'
GROUP BY Location, Population
ORDER BY PercentagePopulationInfected desc;

-- showing countries with highest death count per population

SELECT Location, MAX(cast(total_deaths AS unsigned)) AS TotalDeathCount
FROM coviddeaths
WHERE continent != '' 
GROUP BY Location
ORDER BY TotalDeathCount desc;

-- break things down by continent 

SELECT continent, MAX(cast(total_deaths AS unsigned)) AS TotalDeathCount
FROM coviddeaths
WHERE continent != '' 
GROUP BY continent
ORDER BY TotalDeathCount desc;

-- showing continents with highest death counts

SELECT location, MAX(cast(total_deaths AS unsigned)) AS TotalDeathCount
FROM coviddeaths
WHERE continent = '' 
GROUP BY location
ORDER BY TotalDeathCount desc; 


-- GLOBAL NUMBERS

SELECT SUM(new_cases) AS Sum_of_new_cases, SUM(CAST(new_deaths AS UNSIGNED)) AS Sum_of_new_deaths, 
SUM(cast(new_deaths AS UNSIGNED))/SUM(new_cases)*100 AS DeathPercentage
FROM coviddeaths
-- WHERE Location like '%states%'
WHERE continent != ''
-- GROUP BY date
ORDER BY 1,2;

-- looking at total population vs vaccination
 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date)
AS RollingPeopleVaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
	ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent != ''
ORDER BY 2,3;

-- use CTE

WITH PopvsVac(Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date)
AS RollingPeopleVaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac  
	ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent != ''
-- ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PopvsVac;


-- Temp table 

DROP TEMPORARY TABLE PercentPopulationVaccinated;

CREATE TEMPORARY TABLE PercentPopulationVaccinated
(
Continent varchar(255),
Location varchar(255),
Date datetime,
Population int,
New_vaccinations int,
RollingPeopleVaccinated int
);
INSERT IGNORE INTO PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date)
AS RollingPeopleVaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac  
	ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent != '';
-- ORDER BY 2,3

SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PercentPopulationVaccinated;

-- creating view to store date for later visualizations

CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date)
AS RollingPeopleVaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac  
	ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent != '';
-- ORDER BY 2,3
 
 SELECT *
 FROM percentpopulationvaccinated;
 
 














