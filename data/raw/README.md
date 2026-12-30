# Data

## `Happiness.csv`

The file of the course, unchanged: the data behind chapter 2 of the World Happiness Report 2019. 1,704 rows, one per country and year,
165 countries, 2005 to 2018. Not every country has every year. Separated by semicolons, with decimal commas.

**Source of the descriptions.** J. F. Helliwell, H. Huang and S. Wang (2019), *Statistical Appendix 1 for Chapter 2 of World Happiness Report
2019*, in [`archive/references/`](../../archive/references/WHR19_Ch2A_Appendix1.pdf). "GWP" is the Gallup World Poll, a survey with about 1,000
people per country and year.

### Columns that are used

| Column | Short name | Meaning | Missing rows |
|---|---|---|---|
| `Country name` | `country` | Country or territory. "Hong Kong S.A.R. of China" is shown as "Hong Kong" | 0 |
| `Year` | `year` | 2005 to 2018 | 0 |
| `Life Ladder` | `score` | **The total score**: average answer to "On which step of the ladder would you say you personally feel you stand at this time?", from 0 (worst possible life) to 10 (best possible life). GWP | 0 |
| `Log GDP per capita` | `gdp` | Natural logarithm of the GDP per person, in international dollars of 2011 with equal purchasing power. World Bank; the values for 2018 are forecasts | 28 |
| `Social support` | `support` | Share of people who have relatives or friends to count on in trouble. GWP | 13 |
| `Healthy life expectancy at birth` | `health` | Years in good health. World Health Organization: estimates for 2000, 2005, 2010, 2015 and 2016. The authors calculated the other years from them, so 2017 and 2018 are extrapolated | 28 |
| `Freedom to make life choices` | `freedom` | Share of people who are satisfied with their freedom to choose what they do with their life. GWP | 29 |
| `Generosity` | `generosity` | Share of people who donated money in the past month, **after the influence of the GDP was taken out** by the authors: above 0 means more than expected for a country with this GDP. GWP | 82 |
| `Perceptions of corruption` | `corruption` | Share of people who say that corruption is widespread in government and business. GWP | 96 |
| `Positive affect` | `positive` | Share of people who laughed, felt joy (and, in some years, happiness) during much of the day before. GWP | 19 |
| `Negative affect` | `negative` | Share of people who felt worry, sadness or anger during much of the day before. GWP | 13 |
| `GINI index (World Bank estimate), average 2000-16` | `gini` | Gini index of incomes: 0 if everybody has the same, 1 if one person has everything. One average per country, from the years that the World Bank has | 26 countries |
| `gini of household income reported in Gallup, by wp5-year` | `gini_survey` | The same index, from the incomes that people named in the survey. From 2009 | 369 |

### Columns that are not used

`Confidence in national government`, `Democratic Quality`, `Delivery Quality`, `Standard deviation of ladder by country-year`,
`Standard deviation/Mean of ladder by country-year`, `GINI index (World Bank estimate)` (single years, none for 2018), and
seven columns `Most people can be trusted, …` with values for few countries or few years.
