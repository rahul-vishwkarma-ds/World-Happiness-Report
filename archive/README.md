# Archive

The original project of the course Case Studies I (April 2024) and its first clean-up (September 2026). Nothing here is needed to
use the project; the regression tests compare the package with the numbers of the report.

| File | What it is |
|---|---|
| `output/Report_Project_1_Descriptive_Statistical_Analysis_corrected.pdf` | The first report; the file is a corrected version of October 2024 |
| `manuscript/` | Its LaTeX source and figures |
| `Rmd/exploratory_analysis.Rmd` | The notebook of the report |
| `R/`, `scripts/`, `output/figures/` | The analysis as a script, with its figures (September 2026) |
| `data/processed_data/cleaned_happiness.csv` | Seven columns of the data, four of them under shorter names |
| `data/metadata/dataset_description.md`, `README_original.md` | The first descriptions of the data and the repository |
| `references/` | The literature: the statistical appendix of the World Happiness Report 2019 (`WHR19_…`), which describes the data; the appendix and the first chapter of the report of 2024 |

The scripts look for the data in `data/raw_data/`; the file is now in `data/raw/`.

## What is wrong or missing in the report

1. **Figure 6 shows the wrong data, and Figure 7 has the wrong title.** "Distribution of Life.Ladder and Log.GDP of India" is a figure of the next course project: ants
   on sandwiches with and without butter, printed twice. Figure 7 is called "Line plot of Life.Ladder of India", but it shows Finland and
   Germany.
2. **Only two of the eight factors** in the data are analysed: GDP and freedom. The assignment asks which factors could be responsible
   for the score; the list of eight is a note on our copy of it.
3. **The rule in the text and the code differ.** The text allows values that are up to 3 years old. The code takes any year, for example
   Cuba 2006 and Guyana 2007.
4. **The formula of the Gini index is the wrong one.** It is the impurity of classification trees, not the inequality of incomes. The
   values come from the World Bank and are not affected.
5. **Two shares are wrong.** "50 % of the countries lie between 0.211 and 0.434" are 75 % of them, from the minimum to the third
   quartile. "More than half of the countries have no average Gini index" is not true: 139 of 165 have one.
6. **"China is far behind" in freedom** comes from box plots that mix all years. In the latest year, China has the highest value of
   the three: 0.895 (2018), Germany 0.877 (2018), Hong Kong 0.831 (2017).
7. **GDP and freedom are read as the quality of Asian food, and as causes of the score** ("a need for improvements in the economy and
   citizens' freedom"). The data have nothing about food, and they do not show causes.
8. **"GDP for 2018 is the average of 16 years"**: the code does not do this, and the file has only 14 years.
9. **"25 % of the world's population"** are 25 % of the countries. Every country counts the same, India as much as Malta.
10. **"Finland is consistently positive"**: its score fell from 7.67 (2006) to 7.35 (2011) and rose to 7.86 (2018) afterwards.
11. **The number of countries is given as 157 and as 151.** The first number cannot be reproduced. The description of the data also
    names the wrong Gini column, and the first README cites the World Happiness Report of 2018 instead of 2019.
