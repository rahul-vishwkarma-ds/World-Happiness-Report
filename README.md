# What Do Happy Countries Have in Common?

Course project "Case Studies I", TU Dortmund University, summer term 2024.
Rahul Vishwkarma, Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab.

"Paul" wants to leave Germany. Where are people most satisfied with their lives, and what do these countries have in common? The data of the
World Happiness Report 2019 give a clear picture. Finland, Denmark and Switzerland have the highest scores. In happier countries, people are
richer, live longer in good health, and have more support and more freedom. But this does not say what the cause is, and richer countries do
not always get happier over time.

![Correlation of eight factors with the total score, with 95 % intervals](report/figures/correlations.png)

## Results

| Factor | Ten highest | Germany | Ten lowest | Correlation with the score |
|---|---|---|---|---|
| GDP per person | 51,400 dollars | 45,700 dollars | 2,000 dollars | **0.76 (0.69 to 0.82)** |
| Healthy life expectancy | 73 years | 72 years | 55 years | **0.76 (0.68 to 0.82)** |
| Social support | 94 % | 92 % | 58 % | **0.73 (0.65 to 0.80)** |
| Freedom to make life choices | 93 % | 88 % | 64 % | 0.56 (0.44 to 0.66) |
| Positive feelings | 82 % | 78 % | 59 % | 0.48 (0.35 to 0.59) |
| Generosity | 0.07 | 0.03 | 0.04 | 0.00 (−0.16 to 0.16) |
| Perceived corruption | 34 % | 50 % | 71 % | −0.38 (−0.51 to −0.24) |
| Negative feelings | 19 % | 24 % | 40 % | −0.50 (−0.61 to −0.37) |

Ten highest and ten lowest: averages of the countries with the highest and lowest total scores. The score is the average answer to the
question how good one's own life is, from 0 (worst possible life) to 10 (best possible life). Correlation: 1 or −1 is a perfect linear
relation, 0 is none; in brackets the 95 % interval. All values are the latest ones from 2015 to 2018, for 156 countries; each correlation
uses the 148 to 155 countries that have both values. The GDP is averaged on the logarithmic scale, so that one very rich country does not
count too much. Generosity: above 0 means more than expected for a country with this GDP. [What each factor means](data/raw/README.md).

- **Highest scores:** Finland (7.86), Denmark (7.65) and Switzerland (7.51). **Lowest:** Afghanistan (2.69), South Sudan (2.82, 2017) and
  Yemen (3.06).
- **Germany is number 15 of 156 with 7.12.** Paul would have to choose well: only 14 countries have a higher score.
- **Two factors need care.** Generosity shows no relation, but the authors of the data already took the influence of the GDP out of it. For
  corruption, a few countries with little corruption make most of the difference
  ([details](notebooks/02_results.md#what-do-happy-countries-have-in-common)).
- **The numbers do not show causes.** The factors belong together: rich countries also have a longer healthy life (correlation 0.85) and
  more support. So the data cannot say which factor matters.

![The ten highest and ten lowest total scores, and Germany](report/figures/ranking.png)

**Richer is not always happier.** India got much richer, but its score fell from 5.35 (2006) to 3.82 (2018). In 45 of 131 countries with at
least 8 years of data, the correlation between score and GDP over the years is negative
([details](notebooks/02_results.md#does-a-country-get-happier-when-it-gets-richer)).

![Total score and GDP per person in Germany, India and Afghanistan over the years](report/figures/years.png)

**Germany, China and Hong Kong.** The assignment asks about these three. Germany has the highest score. Hong Kong is richer, and people live
longer in good health there. In freedom to make life choices, the three are close together, and their order changes from year to year.

![Place of Germany, China and Hong Kong among all countries, for the score and every factor](report/figures/places.png)

*Place among all countries: 75 means that 75 % of the other countries have a lower value. For corruption and negative feelings, a low place
is good.*

**Equal incomes.** Countries with more equal incomes have higher scores: correlation −0.33 (−0.47 to −0.17), 139 countries. The measure is
the Gini index, from 0 (everybody has the same) to 1. It goes from 0.211 (Azerbaijan) to 0.626 (Botswana).

**Missing values.** 8 of 156 countries have no recent value for corruption, among them China, because some questions are not asked
everywhere. A missing value is replaced only by an older value of the same country, at most three years old. An average of the other
countries would typically be further from the truth ([test](notebooks/01_data.md#missing-values)).

**What the data cannot show.** They are averages of countries, not of people. About 1,000 people were asked per country and year, so small
differences can be chance. The GDP of 2018 is a forecast, and the healthy life expectancy after 2016 is extrapolated. The data end in 2018.

On two pages: [report on this analysis](report/01_happiness/01_happiness_report.pdf)
([Markdown](report/01_happiness/01_happiness_report.md)). All tables and figures: [`notebooks/01_data.md`](notebooks/01_data.md) and
[`notebooks/02_results.md`](notebooks/02_results.md).

### Changes since the first report

The [first report](archive/output/Report_Project_1_Descriptive_Statistical_Analysis_corrected.pdf) and the original code are in
[`archive/`](archive/README.md). Its main numbers are reproduced here by tests: the summary of the score, both correlations and the Gini
index. Eleven things were wrong or missing:

1. **One figure showed the wrong data, another had the wrong title.** "Life.Ladder and Log.GDP of India" was a figure of the next course
   project, about ants on sandwiches. The curve of Finland and Germany was called "India".
2. **Only two of the eight factors** in the data were analysed: GDP and freedom.
3. **The text and the code had different rules.** The text allowed values that are up to three years old, the code took any year. Now the
   rule of the text is the main result, and the version of the code is a check. No correlation changes by more than 0.03.
4. **The formula of the Gini index was the wrong one** (that of classification trees). The values are not affected.
5. **Two shares were wrong:** "50 %" of the countries were 75 %, and "more than half have no Gini index" is not true: 139 of 165 have one.
6. **China was called "far behind" in freedom.** This mixed all years. In the latest year, China has the highest value of the three.
7. **GDP and freedom were read as the quality of Asian food, and as causes of the score.** The data have nothing about food, and they do not
   show causes.
8. **"The average of 16 years"** of the GDP is not in the code, and the data have only 14 years.
9. **"25 % of the world's population"** were 25 % of the countries.
10. **"Finland is consistently positive"** was not right: its score fell from 7.67 (2006) to 7.35 (2011) and rose to 7.86 (2018).
11. **The number of countries was given as 157 and as 151**, the description of the data named the wrong Gini column, and the first README
    cited the World Happiness Report of 2018 instead of 2019.

## Method

| Step | Choice | Where |
|---|---|---|
| Data | 1,704 rows, 165 countries, 2005 to 2018; stops if a country has a year twice or a score is impossible | `R/data.R` |
| Latest value | every country and factor by itself, at most 3 years older than 2018, as in the World Happiness Report | `R/data.R` |
| Main result | correlation (Pearson) of the total score with eight factors, with 95 % intervals; by ranks as a check | `R/describe.R` |
| All countries | the same with the latest value of any year: 165 countries | `experiments/01_happiness/` |
| First report | GDP and freedom, only from the year of the score: 151 countries | `experiments/01_happiness/` |
| Over the years | correlation of score and GDP within every country with at least 8 years of data | `R/describe.R` |

The analysis only describes. There is no regression and no test that decides, because the data describe most countries of the world and not
a random sample. All results were known when the plan of the runs was written.

## Setup

R 4.3 or newer, with the exact package versions of the results. Start R in the project folder; the first start installs `renv`:

```bash
Rscript -e 'renv::restore()'
```

## Use the functions

```r
pkgload::load_all()

result <- analyze(load_data(), read_settings("analysis"))
result$ranking        # countries, highest score first
result$correlations   # eight factors, with intervals
```

## Reproduce

```bash
# all three runs again, into a new folder (seconds)
Rscript scripts/run_hypothesis.R experiments/01_happiness --out repeat

# one analysis with other settings
Rscript scripts/analyze.R --name one_year --set max_age=1 --set "factors=[gdp, health]"

# figures, notebooks and report from the records of the runs (the PDF needs pdflatex)
Rscript scripts/make_figures.R
Rscript scripts/render_notebooks.R
Rscript scripts/make_report.R
```

`run_hypothesis.R` skips finished runs and stops if existing results were made with other settings or data than the plan. Every run folder
holds its settings, metrics, figure, git commit and package versions.

## Repository

```
R/                the package happinessfactors
  config.R          YAML files <-> read-only settings
  data.R            course file -> checked table; latest value of every country and factor
  describe.R        ranking, correlations, both ends, missing values, Gini index, changes over the years
  experiments.R     plan, runs, records
  plotting.R        all figures
  format.R          numbers as text
  report.R          text and tables of the report
configs/          paths and default settings of the analysis
scripts/          run_hypothesis.R (all runs), analyze.R (one run), make_figures.R, render_notebooks.R, make_report.R
experiments/      one folder per plan (hypothesis.yaml), one run folder per analysis
notebooks/        01 data, 02 results: source (.Rmd) and page (.md)
tests/            unit tests; regression tests against the first report
data/raw/         the data and their description
docs/             the assignment; the guidelines of the department for reports
report/           one short report per experiment; figures/: the figures of this page and the report
archive/          the original analysis and report
```

A variant is a change on the command line or in a plan, not a new file: `--set KEY=VALUE`.

## Tests

```bash
Rscript -e 'testthat::test_local()'
```

The tests take less than a minute. They compare the package with the numbers of the first report, with small tables made by hand, and with
the functions of R for the same correlations. They also check that the report is made from the records, and that the tables and the main
sentences of this page have the numbers of the records.

## Credits

Data: J. F. Helliwell, H. Huang and S. Wang (2019), *Statistical Appendix 1 for Chapter 2 of World Happiness Report 2019*
([PDF](archive/references/WHR19_Ch2A_Appendix1.pdf)), with the Gallup World Poll, the World Bank and the World Health Organization as
sources.

Course: Prof. Dr. Paul Bürkner, Dr. Daniel Habermann and Lars Kühmichel, TU Dortmund University. They provided the task and the data.
