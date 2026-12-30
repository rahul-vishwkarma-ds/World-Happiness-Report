# What Do Happy Countries Have in Common?

Rahul Vishwkarma · 30 December 2026

Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund

## Question

"Paul" wants to leave Germany. Where are people most satisfied with their lives, and what do these countries have in common? The data are those of the World Happiness Report 2019. **Statement of the plan:** in happier countries, people are richer, live longer in good health, have more support and more freedom. All results were known before this version was planned: it is a corrected analysis of the course project of 2024. It describes countries and does not show causes.

## Setup

| Data |  |
| --- | --- |
| Rows | 1,704: 165 countries, 2005 to 2018 |
| Total score | average answer, 0 (worst possible life) to 10 (best possible life) |
| Factors | eight, see the table below |
| Countries | 156 with a score from 2015 or later; 136 of them from 2018 |

| Analysis |  |
| --- | --- |
| Values | latest value of every country and factor, at most 3 years older than 2018 |
| Main result | correlation of every factor with the total score (Pearson) |
| Checks | correlation by ranks; all countries, any year; the report's selection |
| Software | R 4.3.3 |

## Results

| Factor | Ten highest | Germany | Ten lowest | Correlation with the score |
| --- | ---: | ---: | ---: | ---: |
| GDP per person | 51,400 dollars | 45,700 dollars | 2,000 dollars | 0.76 (0.69 to 0.82) |
| Healthy life expectancy | 73 years | 72 years | 55 years | 0.76 (0.68 to 0.82) |
| Social support | 94 % | 92 % | 58 % | 0.73 (0.65 to 0.80) |
| Freedom to make life choices | 93 % | 88 % | 64 % | 0.56 (0.44 to 0.66) |
| Positive feelings | 82 % | 78 % | 59 % | 0.48 (0.35 to 0.59) |
| Generosity | 0.07 | 0.03 | 0.04 | 0.00 (−0.16 to 0.16) |
| Perceived corruption | 34 % | 50 % | 71 % | −0.38 (−0.51 to −0.24) |
| Negative feelings | 19 % | 24 % | 40 % | −0.50 (−0.61 to −0.37) |

Averages of the ten countries with the highest and the ten with the lowest scores; countries without a value are left out. The GDP is averaged on the logarithmic scale, so that one very rich country does not count too much. Generosity: above 0 means more than expected for a country with this GDP. Each correlation uses 148 to 155 countries.

![Correlation of every factor with the total score, with 95 % intervals. Blue: zero is not in the interval.](../figures/correlations.png)

Correlation of every factor with the total score, with 95 % intervals. Blue: zero is not in the interval.

## Findings

**Most and least satisfied.** Highest: Finland (7.86), Denmark (7.65) and Switzerland (7.51). Lowest: Afghanistan (2.69), South Sudan (2.82, 2017) and Yemen (3.06). Germany is number 15 of 156 with 7.12.

**In happier countries, people are richer, live longer in good health and have more support.** These three correlations are the strongest (0.76, 0.76 and 0.73). Freedom (0.56) and positive feelings (0.48) follow.

**Two factors need care.** Generosity shows no relation, but the authors already took the influence of the GDP out of it. Corruption has −0.38, but only −0.20 by ranks: a few countries with little corruption make the difference.

**The factors belong together.** GDP and healthy life expectancy have a correlation of 0.85 with each other. So the data do not say which factor matters, and they do not show causes.

**The choice of the countries does not matter much.** With the latest values of any year, all 165 countries are in, and no correlation changes by more than 0.03.

# Three Countries, Fourteen Years and the First Report

Germany, China and Hong Kong; richer and happier over time; what was corrected; what the data cannot say

## Germany, China and Hong Kong

Germany has the highest score of the three (7.12), before Hong Kong (5.36, 2017) and China (5.13). Hong Kong is richer than Germany, and people live longer in good health there. In freedom to make life choices, China has the highest latest value (90 %; Germany 88 %, Hong Kong 83 %). But this value changes a lot: in Germany, it was between 77 % and 91 % since 2005.

![Place among all countries. For corruption and negative feelings, a low place is good.](../figures/places.png)

Place among all countries. For corruption and negative feelings, a low place is good.

## Does a country get happier when it gets richer?

Not always. India got much richer, but its score fell from 5.35 (2006) to 3.82 (2018); the correlation over the years is −0.94. In 45 of 131 countries with at least 8 years of data, this correlation is negative; India has the lowest. So "richer is happier" is true between countries, but not for every country over time.

![Total score and GDP per person (logarithm) over the years.](../figures/years.png)

Total score and GDP per person (logarithm) over the years.

## Unequal incomes and missing values

**Countries with more equal incomes have higher scores:** correlation −0.33 (−0.47 to −0.17) with the Gini index, 139 countries. The index goes from Azerbaijan (0.211) to Botswana (0.626); Germany has 0.306. It is the World Bank's average of 2000 to 2016, because there is no value for 2018. An index from incomes named in the survey gives −0.40.

**Values are not missing by chance.** 8 of 156 countries have no recent value for corruption, among them China: in several countries, these questions were not asked. A missing value is replaced only by an older value of the same country, which is typically closer to the truth than the average of the others (notebook).

## What changed since the first report

**Wrong figures.** "Life.Ladder and Log.GDP of India" showed ants on sandwiches, from the next course project; the curve of Finland and Germany was called "India".

**Missing parts.** Only two of the eight factors were analysed, GDP and freedom. The text allowed values that are up to three years old, but the code took any year.

**Statements without support.** China was called "far behind" in freedom, GDP and freedom were read as the quality of Asian food and as causes of the score, and shares of countries as shares of the world's population.

**Wrong formula.** The printed formula was not that of the Gini index of incomes. The values were right.

**The report's correlations are reproduced:** 0.753 (GDP) and 0.506 (freedom), 151 countries.

## Limits

Averages of countries, not of people: India counts as much as Malta. About 1,000 people per country and year, so small differences can be chance. The GDP of 2018 is a forecast, and the healthy life expectancy after 2016 is extrapolated. The data end in 2018.

## Sources

J. F. Helliwell, H. Huang, S. Wang (2019), Statistical Appendix 1 for Chapter 2 of World Happiness Report 2019 (data and definitions). Task and data file: Case Studies I, TU Dortmund, summer 2024.
