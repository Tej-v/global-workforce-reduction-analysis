# Global Workforce Reduction Analysis

**MySQL 8.0 · Data cleaning · Exploratory data analysis · 2020–2026**

Reported layoffs peaked in **2023**, when companies in this dataset reported **265,660 job cuts**. This project uses SQL to examine when layoffs accelerated, which companies reported the largest reductions, and how the totals varied by industry, country and funding stage.

[View the SQL analysis](Data%20Cleaning%20and%20EDA%20World_Layoffs.sql) · [Explore the dataset](layoffs.csv)

## Key findings

- **2023 marked a sharp increase.** Reported layoffs rose 60.8% from 165,189 in 2022, then fell 41.9% to 154,422 in 2024.
- **The United States accounted for 67.3% of the 2023 total.** Records grouped under the United States reported 178,725 layoffs, followed by India with 16,398 and Germany with 13,199.
- **Amazon, Google and Microsoft led the 2023 company rankings.** Together they reported 40,533 layoffs, or 15.3% of that year's total.

### Annual reported layoffs

| Year | Reported layoffs |
| --- | ---: |
| 2020 | 80,998 |
| 2021 | 15,823 |
| 2022 | 165,189 |
| **2023** | **265,660** |
| 2024 | 154,422 |
| 2025 | 122,606 |
| 2026 | 165,118 |
| **Total** | **969,816** |

The figures come from the supplied CSV after applying the script's duplicate and missing-value rules. The file contains **4,754 source records** across 11 fields. The 2026 snapshot ends in December before year-end.

## How the analysis works

1. **Preserve the raw data.** Copy the source table into staging tables so the original records remain available for comparison.
2. **Identify duplicates.** Use a common table expression (CTE) and `ROW_NUMBER()` to flag repeated records, inspect them and retain one row per group.
3. **Standardize fields.** Trim company, industry, location and country names. Convert the event and entry dates with `STR_TO_DATE()` and review missing values.
4. **Compare reported reductions.** Aggregate headcounts by company, industry, country, funding stage and year. Use `DENSE_RANK()` to return the five highest company ranks each year, including ties.
5. **Track change over time.** Calculate monthly totals and a running sum to show how quickly reported layoffs accumulated.

## Example query

This query shows each month's reported layoffs alongside the cumulative total. Months with no dated records are omitted.

```sql
WITH monthly AS (
    SELECT DATE_FORMAT(`date`, '%Y-%m') AS report_month,
           SUM(total_laid_off) AS monthly_layoffs
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY DATE_FORMAT(`date`, '%Y-%m')
)
SELECT report_month,
       monthly_layoffs,
       SUM(monthly_layoffs) OVER (ORDER BY report_month) AS cumulative_layoffs
FROM monthly
ORDER BY report_month;
```

## Run the project

1. Open a fresh schema in MySQL 8.0 and import `layoffs.csv` into a table named `layoffs`. Keep the CSV column order and use text fields initially. Preserve blank layoff fields as empty strings for the script's cleaning checks.
2. Run `SELECT COUNT(*) FROM layoffs;` and verify that the import contains 4,754 rows. The count in the SQL comment refers to a different row count.
3. Review the two staging notes below before running the SQL file section by section. Inspect the flagged duplicates before executing the deletion.
4. Run the exploratory queries against `layoffs_staging2`. The script disables safe updates, so restore the previous session setting afterward. Use a fresh schema for a repeat run because the script creates both staging tables.

### Staging notes

- The source includes fractional funding amounts and blanks. Change `funds_raised` in the `layoffs_staging2` definition from `INT` to `TEXT` to preserve the source values during import.
- The supplied duplicate checks use `'date'`, which MySQL treats as constant text. To distinguish events by date, use the column identifier `date` in each `PARTITION BY` clause. Recheck totals after changing the grouping rule.

## Interpretation

The dataset tracks reported events. A company can appear multiple times, and some reports include only a percentage. Those records cannot contribute a headcount to the totals. Country and industry comparisons reflect the reports captured in this file. Calculating layoff rates would also require workforce sizes for each group.
