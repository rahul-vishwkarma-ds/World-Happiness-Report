# Restructure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the repository into the R package `happinessfactors` with the structure of the Ants and Aspirin projects: correlations of all eight
factors with the total score as the main result, the report's version as a second block, the original project in `archive/`.

**Architecture:** CSV -> checked table (`data.R`) -> latest value of every country and factor -> ranking, correlations, missing values
(`describe.R`) -> records (`experiments.R`). One function makes all runs; only the settings differ. What does not depend on the settings (Gini index,
changes over the years) is in `data_summary.json`.

**Tech Stack:** R 4.3.3, ggplot2, yaml, jsonlite, knitr, testthat, pkgload, withr, renv; pdflatex.

**Spec:** `docs/superpowers/specs/2026-12-30-restructure-design.md`. **Template:** `../Ants-Attraction-to-Sandwiches` (branch `restructure`).

## Global Constraints

- Only branch `restructure`; `main` stays as it is; nothing is pushed.
- Package versions: Posit Package Manager snapshot 2026-12-29, fixed in `renv.lock` with `"snapshot.dev": true`. No `dplyr`, `tidyverse`, `corrplot`.
- Conventions of the Ants project: header comment with usage in every file, lines up to 120 characters, plain English.
- Descriptive only: no regression, no p-value as a result, never "makes happy", "leads to" or "because of" for a factor; nothing about food.
- "Countries", never "people" or "population", for shares. Values with their year if it is not 2018.
- No matriculation number outside `archive/`. Every number in README and report comes from a committed record.

## Review Focus

- The CSV has a byte-order mark, semicolons and decimal commas: columns are read as numbers, or loading stops (Task 2).
- A country has no value of a factor at all, or only an old one: `NA` with no year, never an old value without notice (Task 2).
- `same_year: true` with a country whose last score has no value of a factor: `NA`, not an earlier value (Task 2).
- A factor has no variation or fewer than 4 countries: stop and name it instead of an interval of `NaN` (Task 3).
- China has no corruption value: figures and tables say "no data", and nothing is drawn at 0 (Task 4, 7).

---

### Task 1: Archive, package, settings

**Files:** `git mv` to `archive/`: `R/`, `Rmd/`, `scripts/`, `manuscript/`, `output/` (without `project_1_eng.pdf`), `references/`, `data/metadata/`,
`data/processed_data/`, `README.md` (as `README_original.md`). `data/raw_data/Happiness.csv` -> `data/raw/`; `output/project_1_eng.pdf` ->
`docs/assignment.pdf`; `Guidelines_for_reports.pdf` from the Ants project. Create `archive/README.md`, `DESCRIPTION`, `NAMESPACE`, `.Rbuildignore`,
`.gitignore`, `.gitattributes`, `.Rprofile`, `renv.lock`, `R/config.R`, `R/format.R`, `configs/{paths,analysis}.yaml`, `tests/testthat.R`,
`tests/testthat/test-{config,format}.R`.

**Produces:** `project_root()`; `read_settings(section, changes = list(), path = NULL)`; `write_settings(settings, path)`; `parse_changes(items)`;
`number(x, digits)`, `interval(rows, digits)`.

- [ ] Every file of the deletion list is in the history (`git hash-object`); then delete them (approved)
- [ ] `git mv`; `git rm --cached .Rhistory` (the file stays); commit alone, so that git shows pure renames
- [ ] Settings: `paths`: `data: data/raw/Happiness.csv`, `experiments: experiments`, `figures: report/figures`; `analysis`: `max_age: 3` (or `any`),
  `same_year: false`, `factors: [gdp, support, health, freedom, generosity, corruption, positive, negative]`, `complete: false`, `level: 0.95`.
  `same_year` is not in the spec: the report used only values of the year of the score, and 0.753 / 0.506 need this
- [ ] Tests first: defaults; YAML round trip, also with one factor and with `any`; unknown and missing keys stop; `max_age=-1`, `max_age=1.5`,
  `max_age=old`, `same_year=maybe`, `factors=[gdp, money]`, `factors=[]`, `factors=[gdp, gdp]`, `level=95` stop and name what is possible; read-only;
  the lock file has every package of `DESCRIPTION`; `number()` and `interval()` with a real minus sign
- [ ] `renv` library from the snapshot; `archive/README.md` with files and the eleven errors; tests pass; commit

### Task 2: Data

**Files:** `R/data.R`, `data/raw/README.md`, `tests/testthat/test-data.R`.

**Produces:** `FACTORS`: data.frame[key, column, label], in the order of the settings. `load_data(path)` -> data.frame[country, year, score, the eight
keys, gini], 1,704 rows. `check_table(raw)`: the same from the raw table, for tests. `latest_values(data, settings)` -> data.frame[country, year, score,
the chosen keys, `<key>_year`], one row per country, sorted by score from high to low; `year` is the year of the score.

- `max_age`: years before `max(data$year)`, for the score and for each factor. `same_year`: a factor only in the year of the score. `complete`: only
  countries with all chosen factors.
- "Hong Kong S.A.R. of China" is shown as "Hong Kong"; the other names stay as in the file. `gini` is the average of the World Bank, 2000 to 2016.

- [ ] Tests, real file: 1,704 rows, 165 countries, 2005 to 2018; score never missing; missing per factor 28, 13, 28, 29, 82, 96, 19, 13; Finland 2018: 7.858
- [ ] Tests, wrong data: missing column, country twice in one year, score 11, text in a number column, empty country, two Gini values in one country: each stops
  and names it
- [ ] Tests by hand, three small countries with gaps: own latest value with its year; `max_age: 3` and `any`; `same_year`; `complete`; order
- [ ] Tests, real file: 156 countries (165 with `any`); left out Angola, Belize, Cuba, Djibouti, Guyana, Oman, Somaliland region, Sudan, Suriname
- [ ] Implement; tests pass; commit

### Task 3: Descriptions

**Files:** `R/describe.R`, `tests/testthat/{test-describe,test-original-report}.R`.

**Produces:** `analyze(data, settings)` -> list(countries, score, ranking, correlations, missing). `score`: list(mean, min, q1, median, q3, max).
`ranking`: data.frame[rank, country, year, score]. `correlations`: data.frame[factor, label, estimate, low, high, countries, by_ranks, older], ordered from the
highest to the lowest estimate; `older` counts values older than the score. `missing`: list(factor = countries).
`data_summary(data)` -> list(rows, countries, years, missing_values, gini, within, series, compare): `gini` list(countries, min, q1, median, q3, max, lowest,
highest, germany, correlation); `within` list(countries, negative, median, lowest) for countries with at least 8 years; `series` [country, year, score,
gdp] for Germany, Afghanistan, India, Finland, China, Hong Kong; `compare` [country, measure, label, value, year, below], `below` = percent of the
other countries with a lower value, for Germany, China, Hong Kong in score and all factors.
`correlate(x, y, level)` -> list(estimate, low, high, countries, by_ranks).

- `correlate`: interval with Fisher's transformation, as in `cor.test`. The Gini block uses the default settings, with `max_age: any`, so that all 139
  countries are in.

- [ ] Tests by hand: `correlate` equals `cor.test` and `cor(method = "spearman")` with gaps; 3 countries or a constant factor stop; `within` with three small
  countries (one up, one down, one too short); `below` with five countries
- [ ] Regression, report: Table 1 (5.461, 2.694, 4.659, 5.472, 6.235, 7.858); correlations 0.753 and 0.506 with 151 countries; Gini 0.211, 0.326, 0.380,
  0.435, 0.626
- [ ] Regression, main result: the eight correlations, intervals and numbers of the spec; Germany rank 15 of 156; no value with `any` differs by more than 0.03
- [ ] Regression, years: 45 of 131 negative; India −0.94; Gini correlation −0.33 (−0.47 to −0.17); China without corruption
- [ ] Implement; tests pass; commit

### Task 4: Figures

**Files:** `R/plotting.R`, `tests/testthat/test-plotting.R`.

**Produces:** `plot_correlations(rows)`; `plot_ranking(ranking)`; `plot_three(compare)`; `plot_years(series)`; `ranking_rows(ranking)` (ten highest,
Germany, ten lowest); `save_figure(figure, path, width, height)`.

- `plot_correlations`: eight rows from high to low, zero line, axis −1 to 1; blue if zero is not in the interval, gray otherwise; numbers at the right.
- `plot_ranking`: points on one axis, Germany marked. `plot_three`: `below` on 0 to 100 per measure, one color per country, names at the points or in the legend, "no
  data" for China's corruption. `plot_years`: two panels, score and GDP, with one line each for Germany, Afghanistan and India, labels at the ends.
- Colors: blue `#257de0`, orange `#f47230`, green `#0f8f6f`; checked with the validator (no FAIL, two WARN: direct labels are needed).

- [ ] Tests: rows and order; 21 rows of the ranking; "no data" exists exactly once; all figures are drawn without warnings
- [ ] Look at all images; commit

### Task 5: Plan, runs, scripts

**Files:** `R/experiments.R`, `scripts/{analyze,run_hypothesis,make_figures}.R`, `experiments/01_happiness/`, `report/figures/{correlations,ranking,three,years}.png`,
`tests/testthat/test-experiments.R`.

**Produces:** as in the Ants project: `read_plan`, `run_plan`, `run_analysis(folder, settings)`, `read_run`, `is_finished`, `check_run`, `next_run_folder`,
`read_arguments`, `read_json`, `write_json`. Figure of a run folder: `correlations.png`.

- Runs: `r01_three_years` (defaults), `r02_all_countries: {max_age: any}`, `r03_report: {max_age: any, same_year: true, factors: [gdp, freedom], complete:
  true}`, all with every setting written out. The plan says that the results were known when it was written, and that no test decides.

- [ ] Tests as in the Ants project; new: `factors` as a list is compared and printed correctly; a changed CSV stops the plan
- [ ] Implement; commit the code; run the plan; commit the results, so that the records name a clean commit

### Task 6: Notebooks

**Files:** `notebooks/{01_data,02_results}.Rmd`, `.md`, `figures/`, `scripts/render_notebooks.R`.

- [ ] `01_data`: variables, countries per year, missing values and why an average is a bad replacement, what `max_age` changes, Gini index and its right formula
- [ ] `02_results`: ranking; eight correlations, three runs side by side; factors among each other; Germany / China / Hong Kong; over the years; within
  countries; Gini and score; limits
- [ ] Render; look at every image; commit

### Task 7: Report and README

**Files:** `R/report.R`, `scripts/make_report.R`, `report/01_happiness/01_happiness_report.{md,tex,pdf}`, `README.md`, `tests/testthat/test-report.R`.

- [ ] Two pages: question, data, correlations with figure, highest and lowest countries; page 2: three countries, over the years, Gini index, missing values, what
  changed, limits, sources (Helliwell, Huang and Wang 2019)
- [ ] README in the order of the Ants project, with the eleven corrections, "no causes" near the main result, credits
- [ ] Tests: committed `.md` and `.tex` equal the generated ones; every decimal number of the README's results is in a record; the README's tables equal the records;
  no word about food as a finding, and none of the words of the Global Constraints
- [ ] Look at both PDF pages; commit

### Task 8: Final check

- [ ] Fresh clone, `renv::restore()` with an empty cache, all tests, `run_hypothesis.R --out`: metrics equal; figures, notebooks, report the same
- [ ] Fresh reviewer on the whole branch; fix what is right
- [ ] Remove `docs/superpowers/`; `git status` clean; `main` unchanged; nothing pushed
