# 1. Data



What is in the data of the World Happiness Report 2019, what is missing, and which values are used. All columns are described in
[`data/raw/README.md`](../data/raw/README.md). This page is made from [`01_data.Rmd`](01_data.Rmd) by `Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

data <- load_data()
settings <- read_settings("analysis")
values <- latest_values(data, settings)
c(rows = nrow(data), countries = length(unique(data$country)), first_year = min(data$year), last_year = max(data$year))
```

```
      rows  countries first_year  last_year 
      1704        165       2005       2018 
```

## The total score and eight factors

One row is one country in one year. The total score is the average answer to this question of the Gallup World Poll: on which step of a ladder
do you stand, from 0 (worst possible life) to 10 (best possible life)? About 1,000 people are asked per country and year.


``` r
columns <- c("score", FACTORS$key)
knitr::kable(data.frame(
  Variable = c("Total score", FACTORS$label), Missing = colSums(is.na(data[columns])),
  Lowest = number(sapply(data[columns], min, na.rm = TRUE)), Median = number(sapply(data[columns], median, na.rm = TRUE)),
  Highest = number(sapply(data[columns], max, na.rm = TRUE)), row.names = NULL), align = "lrrrr")
```



|Variable                     | Missing| Lowest| Median| Highest|
|:----------------------------|-------:|------:|------:|-------:|
|Total score                  |       0|   2.66|   5.34|    8.02|
|GDP per person (logarithm)   |      28|   6.46|   9.41|   11.77|
|Social support               |      13|   0.29|   0.83|    0.99|
|Healthy life expectancy      |      28|  32.30|  65.00|   76.80|
|Freedom to make life choices |      29|   0.26|   0.75|    0.99|
|Generosity                   |      82|  −0.34|  −0.02|    0.68|
|Perceived corruption         |      96|   0.04|   0.81|    0.98|
|Positive feelings            |      19|   0.36|   0.72|    0.94|
|Negative feelings            |      13|   0.08|   0.25|    0.70|

- The GDP per person is a logarithm: one step of 1 means 2.7 times as much money. 9.41 are about
  12,200 international dollars.
- Healthy life expectancy is in years. Support, freedom, corruption and feelings are shares between 0 and 1.
- **Generosity is not a share.** The authors took out the influence of the GDP: above 0, people donate more often than expected for a country with this
  GDP. This has to be remembered when generosity is compared with the score.

## Not every country has every year


``` r
knitr::kable(t(as.matrix(table(data$year))))
```



| 2005| 2006| 2007| 2008| 2009| 2010| 2011| 2012| 2013| 2014| 2015| 2016| 2017| 2018|
|----:|----:|----:|----:|----:|----:|----:|----:|----:|----:|----:|----:|----:|----:|
|   27|   89|  102|  110|  114|  124|  146|  142|  137|  145|  143|  142|  147|  136|

Only 136 countries have a score for 2018. So the latest score of every country is used, if it is not older than
3 years. This is also the rule of the World Happiness Report. It keeps 156 countries:


``` r
knitr::kable(t(as.matrix(table(values$year))))
```



| 2015| 2016| 2017| 2018|
|----:|----:|----:|----:|
|    3|    1|   16|  136|

These countries have only older scores and are left out of the main result:


``` r
old <- latest_values(data, read_settings("analysis", list(max_age = "any")))
old <- old[!old$country %in% values$country, c("country", "year", "score")]
knitr::kable(transform(old[order(old$country), ], score = number(score)), row.names = FALSE, align = "lrr")
```



|country           | year| score|
|:-----------------|----:|-----:|
|Angola            | 2014|  3.79|
|Belize            | 2014|  5.96|
|Cuba              | 2006|  5.42|
|Djibouti          | 2011|  4.37|
|Guyana            | 2007|  5.99|
|Oman              | 2011|  6.85|
|Somaliland region | 2012|  5.06|
|Sudan             | 2014|  4.14|
|Suriname          | 2012|  6.27|

Every factor has its own latest value, with the same limit. The first report took all 165 countries, also with a
score from 2006. This is the run `r02_all_countries`; the [answers are the same](02_results.md#three-ways-to-choose-the-countries).

## Missing values


``` r
missing <- sapply(values[settings$factors], function(value) toString(sort(values$country[is.na(value)])))
knitr::kable(data.frame(Factor = FACTORS$label, Countries = sapply(values[settings$factors], function(value) sum(is.na(value))),
                        Names = missing, row.names = NULL), align = "lrl")
```



|Factor                       | Countries|Names                                                                                   |
|:----------------------------|---------:|:---------------------------------------------------------------------------------------|
|GDP per person (logarithm)   |         4|North Cyprus, Somalia, Syria, Taiwan Province of China                                  |
|Social support               |         1|Qatar                                                                                   |
|Healthy life expectancy      |         4|North Cyprus, Palestinian Territories, Swaziland, Taiwan Province of China              |
|Freedom to make life choices |         1|Qatar                                                                                   |
|Generosity                   |         5|North Cyprus, Qatar, Somalia, Syria, Taiwan Province of China                           |
|Perceived corruption         |         8|Bahrain, China, Jordan, Kuwait, Qatar, Saudi Arabia, Turkmenistan, United Arab Emirates |
|Positive feelings            |         1|Qatar                                                                                   |
|Negative feelings            |         1|Qatar                                                                                   |

**Why are they missing?** Not by chance:

- The statistical appendix of the report says that in several countries, the questions about corruption were not asked. China, Cuba, Oman and
  Turkmenistan have no value for corruption in any year.
- GDP and healthy life expectancy come from the World Bank and the World Health Organization, which have no recent values for some places, for example
  North Cyprus and Taiwan.
- Without the GDP, generosity is missing too, because it is calculated with the GDP.

**What can be done?** Three simple ways are to leave the country out, to use the average of all countries, or to use the last known value of the same country.
The last two can be compared: take every country that has values for 2015 and 2018, pretend that 2018 is unknown, and look how far the replacement
is from the true value. The table shows the median error:


``` r
pairs <- merge(data[data$year == 2015, ], data[data$year == 2018, ], by = "country", suffixes = c("_old", "_true"))
error <- function(key) {
  true <- pairs[[paste0(key, "_true")]]
  own <- pairs[[paste0(key, "_old")]]
  use <- !is.na(true) & !is.na(own)
  others <- (sum(true[use]) - true[use]) / (sum(use) - 1)          # average of the other countries
  c(sum(use), median(abs(others - true[use])), median(abs(own[use] - true[use])))
}
errors <- t(sapply(FACTORS$key, error))
knitr::kable(data.frame(Factor = FACTORS$label, Countries = errors[, 1], `Average of the others` = number(errors[, 2]),
                        `Own value from 2015` = number(errors[, 3]), check.names = FALSE, row.names = NULL), align = "lrrr")
```



|Factor                       | Countries| Average of the others| Own value from 2015|
|:----------------------------|---------:|---------------------:|-------------------:|
|GDP per person (logarithm)   |       119|                  0.94|                0.07|
|Social support               |       128|                  0.09|                0.03|
|Healthy life expectancy      |       125|                  4.93|                0.90|
|Freedom to make life choices |       126|                  0.08|                0.04|
|Generosity                   |       119|                  0.10|                0.07|
|Perceived corruption         |       119|                  0.11|                0.04|
|Positive feelings            |       127|                  0.09|                0.03|
|Negative feelings            |       127|                  0.07|                0.03|

For every factor, the country's own old value is typically closer to the truth, so it is used if it is at most three years old. If there is none, the country is left out for
this factor only, and notebook 2 shows how many countries are used. (The World Happiness Report goes one step further and estimates corruption for eight countries from another index.)

## The Gini index of incomes

The Gini index says how unequal the incomes in a country are: 0 if everybody has the same, close to 1 if one person has everything. It is half of the average difference
between two people, divided by the average income:

$$G = \frac{\sum_i \sum_j |x_i - x_j|}{2 n^2 \bar{x}}$$


``` r
summary <- data_summary(data)
gini <- summary$gini
gini_index <- function(income) mean(abs(outer(income, income, "-"))) / (2 * mean(income))
c("all the same" = gini_index(c(2, 2, 2, 2)), "one has more" = gini_index(c(1, 1, 1, 5)), "one has everything" = gini_index(c(0, 0, 0, 8)))
```

```
      all the same       one has more one has everything 
             0.000              0.375              0.750 
```

The first report printed another formula with the same name, the impurity of a classification tree. Its values are right, because they come from the World Bank.

**The assignment asks for the last year. The World Bank has no value for 2018 and only one for 2017.** So its average of the years 2000 to 2016 is
used, which exists for 139 of 165 countries:


``` r
knitr::kable(data.frame(Lowest = number(gini$min, 3), `First quartile` = number(gini$q1, 3), Median = number(gini$median, 3),
                        `Third quartile` = number(gini$q3, 3), Highest = number(gini$max, 3), check.names = FALSE))
```



|Lowest |First quartile |Median |Third quartile |Highest |
|:------|:--------------|:------|:--------------|:-------|
|0.211  |0.326          |0.380  |0.435          |0.626   |

``` r
knitr::kable(data.frame(`Most equal` = gini$lowest$country, Gini = number(gini$lowest$gini, 3), `Least equal` = gini$highest$country,
                        ` Gini` = number(gini$highest$gini, 3), check.names = FALSE), align = "lrlr")
```



|Most equal     |  Gini|Least equal  |  Gini|
|:--------------|-----:|:------------|-----:|
|Azerbaijan     | 0.211|Botswana     | 0.626|
|Slovenia       | 0.250|South Africa | 0.624|
|Czech Republic | 0.264|Namibia      | 0.611|
|Ukraine        | 0.265|Brazil       | 0.547|
|Denmark        | 0.267|Honduras     | 0.547|
|Slovakia       | 0.267|Colombia     | 0.542|
|Norway         | 0.272|Panama       | 0.533|
|Sweden         | 0.274|Lesotho      | 0.529|
|Finland        | 0.276|Zambia       | 0.527|
|Algeria        | 0.276|Guatemala    | 0.524|

Germany has 0.306. China has 0.425, and Hong Kong has no value.

The file has a second index, calculated from the incomes that people named in the survey. It has a recent value for
155 of the 156 countries. The two agree only roughly (correlation
0.62), so this one is only a check.

## What the data cannot show

- Every country counts the same: India as much as Malta. The numbers are about countries, not about people.
- About 1,000 answers per country and year: small differences between two countries or two years can be chance.
- People in different countries may understand the ladder differently.
- The GDP of 2018 is a forecast. The World Health Organization has healthy life expectancies for 2000, 2005, 2010, 2015 and 2016 only; the authors calculated the other
  years from them, so the values of 2017 and 2018 are extrapolated.
