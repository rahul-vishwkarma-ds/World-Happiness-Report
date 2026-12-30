# Restructure of the World Happiness Report project: design

Date: 2026-12-30. Branch: `restructure`, from `main`. Status: approved by the owner on 2026-12-30, with the deletions listed below.

Items marked **(my call)** were decided by Claude while writing, not by the owner.

## Intent

The repository holds a finished course project (Case Studies I, TU Dortmund, April 2024). "Paul" wants to leave Germany and looks for a new home
with the data of the World Happiness Report 2019: 165 countries, 2005 to 2018. The owner wants the same structure as `Aspirin-s-Effect-on-Heart-Attacks`
and `Ants-Attraction-to-Sandwiches`, following the report and the assignment.

Readers: people who browse the owner's GitHub profile. They should see within a minute what was done and what came out.

## Goals

1. Same structure and conventions as the other two projects; settings, runs and records are taken from there.
2. All five questions of the assignment are answered: total score and influencing factors, Gini index, missing values, Germany / China / Hong Kong,
   three aspects of our own.
3. All eight factors that the assignment lists, not only two.
4. The report's numbers are reproduced from the raw file by tests; what was wrong is corrected.

## Non-goals and anti-goals

- No regression, no prediction, no ranking of our own. Descriptive only.
- Not: "money makes happy". Correlations between countries do not show causes, and the factors are strongly related to each other
  (GDP and healthy life expectancy: 0.85).
- No statement about food. The data have nothing about it.
- No portfolio page. Nothing is pushed or merged without the owner's word.

## Decided by the owner (2026-12-30)

- All eight factors of the assignment, descriptive only: correlations with intervals, no regression.
- The latest value of a country may be at most 3 years older than 2018, as in the report's text: 156 countries. The version of the code (any year, 165
  countries) is the second block.
- Audience is GitHub only. Sources are the report, the assignment, the appendices of the World Happiness Report and the guidelines for reports.

## What is wrong or missing in the report

1. **Figure 6 shows the wrong data.** "Distribution of Life.Ladder and Log.GDP of India" is the box plot of ants on sandwiches with and without butter,
   from the next course project, twice.
2. **Only two of the eight factors** of the assignment were analysed: GDP and freedom.
3. **The rule in the text and the code differ.** The text allows values up to 3 years old. The code takes any year, for example Cuba 2006 and Guyana 2007.
4. **The formula of the Gini index is the wrong one.** It is the impurity of classification trees, not the inequality of incomes. The values come from the
   World Bank and are not affected.
5. **"50 % of the countries lie between 0.211 and 0.434"**: it is 75 % (from the minimum to the third quartile). **"More than half of the countries have no
   average Gini index"**: 139 of 165 have one.
6. **"China is far behind" in freedom** comes from box plots that mix all years. In the latest year, China has the highest value of the three: China
   0.895 (2018), Germany 0.877 (2018), Hong Kong 0.831 (2017). Hong Kong fell from 0.92 in 2008.
7. **GDP and freedom are read as "quality of Asian food".** Nothing in the data supports this.
8. **GDP for 2018 "is the average of 16 years"**: the code does not do this, and the file has only 14 years.
9. **"25 % of the world's population"** are 25 % of the countries. Every country counts the same, India as much as Malta.
10. **"Finland consistently positive"**: it fell from 7.67 (2006) to 7.35 (2011) and rose to 7.86 afterwards.
11. **The number of countries is given as 157 and as 151**; 157 cannot be reproduced. The description of the data names the wrong Gini column, and the old
    README cites the World Happiness Report of 2018 instead of 2019.

## Feasibility: checked

Run in throwaway scripts on 2026-12-30, so the results are known before the plan is written; the plan will say so.

**Total score.** Highest: Finland 7.86, Denmark 7.65, Switzerland 7.51, Iceland 7.48 (2017), Netherlands 7.46. Lowest: Afghanistan 2.69, South Sudan
2.82 (2017), Yemen 3.06. Germany is number 15 of 156 with 7.12.

**Correlation of each factor with the score**, latest values at most 3 years old, with 95 % intervals:

| Factor | Correlation | Countries |
|---|---|---|
| GDP per person (logarithm) | 0.76 (0.69 to 0.82) | 152 |
| Healthy life expectancy | 0.76 (0.68 to 0.82) | 152 |
| Social support | 0.73 (0.65 to 0.80) | 155 |
| Freedom to make life choices | 0.56 (0.44 to 0.66) | 155 |
| Positive feelings | 0.48 (0.35 to 0.59) | 155 |
| Generosity | 0.00 (−0.16 to 0.16) | 151 |
| Perceived corruption | −0.38 (−0.51 to −0.24) | 148 |
| Negative feelings | −0.50 (−0.61 to −0.37) | 155 |

With all 165 countries, no value changes by more than 0.03. The report's two numbers, 0.753 and 0.506 (151 countries), are reproduced.

**Gini index of incomes** (World Bank, average 2000 to 2016, 139 countries): lowest Azerbaijan 0.211, highest Botswana 0.626, Germany 0.306; eight of the ten
lowest are in Europe.

**Missing values.** The score is never missing. Corruption is missing for China, Bahrain, Jordan, Kuwait, Qatar, Saudi Arabia, Turkmenistan and the United Arab
Emirates. The appendix of the World Happiness Report says that the questions were not asked in some countries. So the gaps are not random, and an average of the other
countries would be a bad replacement. The World Happiness Report uses the last value of the same country, at most 3 years old. This project does the same.

**An answer to the report's puzzle about India.** Richer countries are happier, but India got richer and less happy (score 5.35 in 2006, 3.82 in 2018; correlation over
the years −0.94). India is an extreme case, but not the only one: in 45 of 131 countries with at least 8 years of data, the correlation over the years is negative.

## Proposals that need the owner's word

1. **The three aspects of our own (my call):** (a) Germany, Afghanistan and India over the years, as in the report; (b) does a country get happier when it gets richer? The
   correlation within every country, with India as the example; (c) are countries with more equal incomes happier? Correlation of score and Gini index
   −0.33 (−0.47 to −0.17). The report's outlook suggests (c).
2. **Every factor uses its own latest value (my call).** Example: Jordan has a score for 2018, but its last value for feelings is older. The World Happiness Report does it
   in the same way.
3. **Germany, China and Hong Kong** are compared in all eight factors and over the years, without a statement about food.

## Approaches

| | What | Trade-off |
|---|---|---|
| **A (chosen with the Aspirin project)** | same structure, an R package that works by itself | matches; some helper code is repeated |
| B | shared helper package for the three course projects | no repetition, but no project runs alone |
| C | functions, one script, results, tests | quickest to read, does not match |

## Structure

```
README.md  DESCRIPTION  NAMESPACE  renv.lock  .Rbuildignore  .gitignore  *.Rproj
R/                    the package happinessfactors
  config.R  experiments.R  format.R     from the other two projects
  data.R                raw file -> checked table; latest value of every country and factor
  describe.R            ranking, correlations with intervals, Gini index, missing values, changes over the years
  plotting.R  report.R  figures; text and tables of the report
configs/              paths.yaml, analysis.yaml
scripts/              analyze.R, run_hypothesis.R, make_figures.R, render_notebooks.R, make_report.R
experiments/01_happiness/
  hypothesis.yaml  r01_three_years/  r02_all_countries/  r03_report/
data/raw/             Happiness.csv, README with all variables
notebooks/            01_data, 02_results (.Rmd and .md)
tests/testthat/       unit and regression tests
report/               01_happiness/ (two pages: md, tex, pdf), figures/
docs/                 assignment.pdf, Guidelines_for_reports.pdf
archive/              the original project, with a README
```

## Behaviour

**Data.** `load_data()` stops if a column is missing, if a country has the same year twice, or if a score is outside 0 to 10. `latest_values()` keeps the year of every
value, so that old values are visible.

**Settings.** `max_age` (3, or `any`), `factors` (the eight, or a part), `complete` (true: only countries with all chosen factors, as in the report), `level`.

**Statement of the plan.** "In happier countries, people are richer, live longer in good health, have more support and more freedom." The plan has no test that decides:
the data describe almost all countries, not a random sample. The intervals show how exact a correlation with this number of countries is **(my call)**.

**Records.** Ranking, correlations (Pearson, and by ranks as a check) with intervals and numbers of countries, Gini index, missing values, correlations within the countries,
changes over the years, git commit, package versions.

**Figures (my call).** Main figure: the eight correlations with their intervals. Second: the ten highest and lowest scores and Germany. Third: Germany, China and
Hong Kong. Fourth: Germany, Afghanistan and India over the years.

## README and report

Same order as the other two projects. The first lines answer Paul's question: where are people most satisfied, and what do these countries have in common?

Limits: averages of countries; about 1,000 people asked per country and year; the factors are related to each other; no causes; the data end in 2018. The World Happiness Report
ranks countries by the average of three years, so its order differs a little.

Credits: as in the other projects, plus J. F. Helliwell, H. Huang and S. Wang (World Happiness Report 2019, statistical appendix).

## Archive, and what needs the owner's approval

Moved with `git mv` to `archive/`: `R/`, `Rmd/`, `scripts/`, `manuscript/`, `output/`, `references/` (with the three chapters of the World Happiness Report), `data/metadata/`,
the cleaned data file, the old README. `output/project_1_eng.pdf`, the assignment, becomes `docs/assignment.pdf`.

Deleted, only after approval:

- `analysis/`, `reports/`, `data/raw/Happiness.csv`, `references/assignment_prompt.pdf` and the empty `R/Proj_ICS_1.R`, which git does not track. Every file is also in the git
  history. The report, the assignment and the data are second copies.
- `.Rhistory` is taken out of git and stays on the disk. `.RData` is not in git and stays as it is.

## Tests

- Regression, against the report: Table 1, the correlations 0.753 and 0.506, the numbers of the Gini index, the highest and lowest countries.
- Unit: latest values by hand, also with gaps; intervals equal `cor.test`; wrong data and wrong settings stop; finished runs are skipped.

## Done when

- A fresh clone passes all tests after `renv::restore()`, and `run_hypothesis.R --out` gives the committed metrics.
- Notebooks and report are made by their scripts; every number in README and report is in a record.
- `git status` is clean, `main` is unchanged, nothing is pushed.

## Left to the builder

Names inside the modules, plot styling, order of the commits. This file and the plan are working notes; the last commit removes them.
