SELECT *
FROM layoffs;

SELECT COUNT(*)
FROM layoffs; -- 4186 Records

-- 1. Remove Duplicates
-- 2. Standardize Data
-- 3. Check and remove for Null/Blank Values 
-- 4. Remove any unnecessary columns

create table layoffs_staging
like layoffs;

SELECT *
FROM layoffs_staging;

INSERT layoffs_staging
SELECT * 
FROM   layoffs;

SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, 'date') AS row_num
FROM layoffs_staging;

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, funds_raised, country, date_added ) AS row_num
FROM layoffs_staging
)
SELECT * 
FROM duplicate_cte
WHERE row_num > 1;

SELECT * 
FROM layoffs_staging
WHERE company = 'FNZ';

SELECT * 
FROM layoffs_staging
where TRIM(company) IN ('FNZ', 'iFit', 'Microsoft', 'Rad Power Bikes', 'Zymergen');

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `total_laid_off` text,
  `date` text,
  `percentage_laid_off` text,
  `industry` text,
  `source` text,
  `stage` text,
  `funds_raised` int DEFAULT NULL,
  `country` text,
  `date_added` text, 
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT * 
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, funds_raised, country, date_added ) AS row_num
FROM layoffs_staging;

SELECT * 
FROM layoffs_staging2;

SELECT * 
FROM layoffs_staging2
where row_num >1;

SET SQL_SAFE_UPDATES = 0;
DELETE  
FROM layoffs_staging2
where row_num >1;

SELECT * 
FROM layoffs_staging2
WHERE  row_num >1;	

SELECT * 
FROM layoffs_staging2;

SET SQL_SAFE_UPDATES = 0;

SELECT * 
FROM layoffs_staging2;


-- Standardizing Data

SELECT COMPANY, TRIM(COMPANY)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

SELECT DISTINCT(INDUSTRY)
FROM layoffs_staging2
ORDER BY 1;


SELECT Industry, TRIM(Industry)
FROM layoffs_staging2;
UPDATE layoffs_staging2
SET industry = TRIM(industry);

SELECT DISTINCT(LOCATION)
FROM layoffs_staging2
ORDER BY 1;


SELECT location, TRIM(location)
FROM layoffs_staging2;
UPDATE layoffs_staging2
SET location = TRIM(location);

SELECT DISTINCT(country)
FROM layoffs_staging2
ORDER BY 1;
SELECT country, TRIM(country)
FROM layoffs_staging2;
UPDATE layoffs_staging2
SET country = TRIM(country);

SELECT *
FROM layoffs_staging2;

-- Changing to Date Type

SELECT `date`,
str_to_date(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = str_to_date(`date`, '%m/%d/%Y')
WHERE `date` IS NOT NULL
  AND TRIM(`date`) <> '';



SELECT `date_added`,
str_to_date(`date_added`, '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date_added` = str_to_date(`date_added`, '%m/%d/%Y')
WHERE `date_added` IS NOT NULL
  AND TRIM(`date_added`) <> '';
  
  
SELECT *
FROM layoffs_staging2
WHERE TRIM(`date`) = '';
UPDATE layoffs_staging2
SET `date` = NULL
WHERE TRIM(`date`) = '';
SELECT *
FROM layoffs_staging2
WHERE TRIM(`date`) = '';

  
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging2
WHERE TRIM(`date_added`) = '';
UPDATE layoffs_staging2
SET `date_added` = NULL
WHERE TRIM(`date_added`) = '';
SELECT *
FROM layoffs_staging2
WHERE TRIM(`date_added`) = '';

  
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date_added` DATE;

SELECT * 
FROM layoffs_staging2;

-- Removing Null/Blank Values

SELECT *
FROM layoffs_staging2
WHERE total_laid_off = ''  
AND percentage_laid_off = '';

DELETE
FROM layoffs_staging2
WHERE total_laid_off = ''  
AND percentage_laid_off = '';

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;

SELECT * 
FROM layoffs_staging2;

SELECT * 
FROM layoffs_staging2
WHERE industry IS NULL OR industry = '';

SELECT * 
FROM layoffs_staging2
WHERE company = 'Appsmith';

UPDATE  layoffs_staging2
SET industry = 'N/A' 
WHERE company = 'Appsmith';

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT *
FROM layoffs_staging2
WHERE country IS NULL OR country = '';

SELECT * 
FROM layoffs_staging2
WHERE company = 'Ludia';

UPDATE  layoffs_staging2
SET country = 'Canada' 
WHERE company = 'Ludia';

UPDATE layoffs_staging2
SET total_laid_off = NULL
WHERE total_laid_off = '';



-- EDA

SELECT * 
FROM layoffs_staging2;

SELECT MAX(total_laid_off) , MAX(percentage_laid_off)
FROM layoffs_staging2;

SELECT * 
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

SELECT * 
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised DESC;

SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;

SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;

SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY SUBSTRING(`date`,1,7)
ORDER BY 1 ASC;

WITH Rolling_total AS
(
SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY SUBSTRING(`date`,1,7)
ORDER BY 1 ASC
)

SELECT `Month`, total_off,
SUM(total_off) OVER(ORDER BY `Month`) AS rolling_total
FROM Rolling_total;

SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH Company_Year (company, years, total_laid_off) AS
(
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
), company_year_rank AS
(
SELECT * ,
	   DENSE_RANK() OVER(PARTITION BY years Order by total_laid_off DESC) AS ranking
FROM Company_Year
WHERE years IS NOT NULL 
)
SELECT *
FROM company_year_rank 
WHERE ranking <=5;


