# 2. Results



All tables and figures of the three runs, read from the records in [`experiments/01_happiness`](../experiments/01_happiness/hypothesis.yaml). The data are
described in [`01_data.md`](01_data.md). This page is made from [`02_results.Rmd`](02_results.Rmd) by `Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

folder <- file.path(read_settings("paths")$experiments, "01_happiness")
labels <- c(r01_three_years = "**2015 to 2018 (main result)**", r02_all_countries = "Any year, all countries",
            r03_report = "Report of 2024")
runs <- lapply(names(labels), function(label) read_run(file.path(folder, label))$metrics)
names(runs) <- names(labels)
main <- runs$r01_three_years
summary <- read_json(file.path(folder, "data_summary.json"))
data <- load_data()
values <- latest_values(data, read_settings("analysis"))
```

## Where are people most satisfied?


``` r
plot_ranking(main$ranking)
```

![The ten highest and ten lowest total scores, and Germany. Year in brackets if it is not 2018](figures/02_results_ranking-1.png)


``` r
knitr::kable(data.frame(Mean = number(main$score$mean), Lowest = number(main$score$min), `First quartile` = number(main$score$q1),
                        Median = number(main$score$median), `Third quartile` = number(main$score$q3), Highest = number(main$score$max),
                        check.names = FALSE), align = "rrrrrr")
```



| Mean| Lowest| First quartile| Median| Third quartile| Highest|
|----:|------:|--------------:|------:|--------------:|-------:|
| 5.47|   2.69|           4.66|   5.48|           6.24|    7.86|

A quarter of the 156 countries has a score above 6.24. Germany is number
15. The World Happiness Report ranks by the average of three years, so its order differs a little.

## What do happy countries have in common?

Averages of the ten countries with the highest and of the ten with the lowest scores:


``` r
ends <- main$ends
show <- function(column) mapply(with_unit, column, ends$factor)
knitr::kable(data.frame(Factor = sub(" (logarithm)", "", ends$label, fixed = TRUE), `Ten highest` = show(ends$highest),
                        `Ten lowest` = show(ends$lowest), `All countries` = show(ends$all), check.names = FALSE), align = "lrrr")
```



|Factor                       |    Ten highest|    Ten lowest|  All countries|
|:----------------------------|--------------:|-------------:|--------------:|
|GDP per person               | 51,400 dollars| 2,000 dollars| 10,600 dollars|
|Social support               |           94 %|          58 %|           80 %|
|Healthy life expectancy      |       73 years|      55 years|       64 years|
|Freedom to make life choices |           93 %|          64 %|           78 %|
|Generosity                   |           0.07|          0.04|          −0.02|
|Perceived corruption         |           34 %|          71 %|           74 %|
|Positive feelings            |           82 %|          59 %|           71 %|
|Negative feelings            |           19 %|          40 %|           30 %|

The GDP is averaged on the logarithmic scale, so that one very rich country does not count too much. Countries without a value are left out: among the ten lowest,
Syria has no GDP and no generosity.

All countries together: the correlation of every factor with the total score.


``` r
plot_correlations(main)
```

![Correlation of every factor with the total score, with 95 % intervals. Blue: the interval does not contain zero](figures/02_results_correlations-1.png)


``` r
points <- do.call(rbind, lapply(seq_len(nrow(FACTORS)), function(i) {
  data.frame(score = values$score, value = values[[FACTORS$key[i]]], label = factor(FACTORS$label[i], levels = FACTORS$label))
}))
ggplot2::ggplot(points[!is.na(points$value), ], ggplot2::aes(x = value, y = score)) +
  ggplot2::geom_point(color = BLUE, alpha = 0.5, size = 1.2) +
  ggplot2::facet_wrap(~ label, scales = "free_x", nrow = 2) +
  ggplot2::labs(x = NULL, y = "Total score") + theme_report() +
  ggplot2::theme(strip.text = ggplot2::element_text(size = 9))
```

![Every point is a country: its latest total score and its latest value of the factor](figures/02_results_scatter-1.png)

**How sure is this?** The plan has no test that decides, because the data describe most countries of the world and not a random sample. The interval shows how
exact a correlation of about 150 countries is. The correlation by ranks (Spearman) is a check that a few unusual countries cannot change much:


``` r
rows <- main$correlations
knitr::kable(data.frame(Factor = rows$label, Correlation = interval(rows), `By ranks` = number(rows$by_ranks), Countries = rows$countries,
                        `Older than the score` = rows$older, check.names = FALSE), align = "lrrrr")
```



|Factor                       |            Correlation| By ranks| Countries| Older than the score|
|:----------------------------|----------------------:|--------:|---------:|--------------------:|
|GDP per person (logarithm)   |    0.76 (0.69 to 0.82)|     0.78|       152|                    8|
|Healthy life expectancy      |    0.76 (0.68 to 0.82)|     0.78|       152|                    0|
|Social support               |    0.73 (0.65 to 0.80)|     0.78|       155|                    0|
|Freedom to make life choices |    0.56 (0.44 to 0.66)|     0.53|       155|                    0|
|Positive feelings            |    0.48 (0.35 to 0.59)|     0.47|       155|                    1|
|Generosity                   |   0.00 (−0.16 to 0.16)|     0.01|       151|                    9|
|Perceived corruption         | −0.38 (−0.51 to −0.24)|    −0.20|       148|                    3|
|Negative feelings            | −0.50 (−0.61 to −0.37)|    −0.49|       155|                    1|

**Corruption is special.** By ranks, the correlation is only −0.20. In the figure, most countries are on the
right side, where many people see corruption, and there the score can be high or low.


``` r
few <- values$corruption < 0.5 & !is.na(values$corruption)
rest <- correlate(values$score[!few], values$corruption[!few], 0.95)
low_score <- values$country[few & values$score < 6]
```

In 17 countries, less than half of the people see widespread corruption. 14 of them have a score above 6; the others are
Hong Kong, Somalia and Rwanda. In all other countries, there is almost no relation between corruption and score (correlation −0.05).

**Generosity** has a correlation of about zero. But its values are already adjusted for the GDP by the authors. So this does not say that people donate equally
often in rich and poor countries.

## The factors belong together

Rich countries also have a longer healthy life and more support. The strongest correlations between two factors:


``` r
between <- main$between[order(-abs(main$between$estimate)), ][1:6, ]
name <- function(key) sub(" (logarithm)", "", FACTORS$label[match(key, FACTORS$key)], fixed = TRUE)
knitr::kable(data.frame(First = name(between$first), Second = name(between$second), Correlation = number(between$estimate),
                        Countries = between$countries), align = "llrr", row.names = FALSE)
```



|First                        |Second                  | Correlation| Countries|
|:----------------------------|:-----------------------|-----------:|---------:|
|GDP per person               |Healthy life expectancy |        0.85|       150|
|GDP per person               |Social support          |        0.78|       151|
|Social support               |Healthy life expectancy |        0.76|       151|
|Social support               |Negative feelings       |       −0.67|       155|
|Freedom to make life choices |Positive feelings       |        0.66|       155|
|GDP per person               |Negative feelings       |       −0.57|       151|

So the correlations above cannot be added, and they do not say which of the factors matters. They also do not show causes: money may help people to be satisfied,
satisfied people may work better, or a third thing, like peace or good government, may help both.

## Three ways to choose the countries


``` r
column <- function(run) {
  rows <- run$correlations[match(main$correlations$factor, run$correlations$factor), ]
  ifelse(is.na(rows$estimate), "", interval(rows))
}
table <- data.frame(main$correlations$label, sapply(runs, column))
names(table) <- c("Factor", paste0(labels, ": ", sapply(runs, function(run) run$countries), " countries"))
knitr::kable(table, align = "lrrr", row.names = FALSE)
```



|Factor                       | **2015 to 2018 (main result)**: 156 countries| Any year, all countries: 165 countries| Report of 2024: 151 countries|
|:----------------------------|---------------------------------------------:|--------------------------------------:|-----------------------------:|
|GDP per person (logarithm)   |                           0.76 (0.69 to 0.82)|                    0.76 (0.69 to 0.82)|           0.75 (0.67 to 0.81)|
|Healthy life expectancy      |                           0.76 (0.68 to 0.82)|                    0.75 (0.68 to 0.81)|                              |
|Social support               |                           0.73 (0.65 to 0.80)|                    0.72 (0.64 to 0.79)|                              |
|Freedom to make life choices |                           0.56 (0.44 to 0.66)|                    0.55 (0.43 to 0.65)|           0.51 (0.38 to 0.62)|
|Positive feelings            |                           0.48 (0.35 to 0.59)|                    0.50 (0.37 to 0.60)|                              |
|Generosity                   |                          0.00 (−0.16 to 0.16)|                   0.00 (−0.15 to 0.16)|                              |
|Perceived corruption         |                        −0.38 (−0.51 to −0.24)|                 −0.38 (−0.50 to −0.24)|                              |
|Negative feelings            |                        −0.50 (−0.61 to −0.37)|                 −0.48 (−0.59 to −0.35)|                              |

The second column takes the latest value of any year. No correlation changes by more than
0.03.
The third gives the two numbers of the first report: it uses a factor only from the year of the score, and only countries that have both factors.

## Germany, China and Hong Kong


``` r
plot_places(summary$compare)
```

![Place of the three countries among all countries. For corruption and negative feelings, a low place is good](figures/02_results_places-1.png)


``` r
compare <- summary$compare
text <- ifelse(is.na(compare$value), "no data", number(compare$value))
wide <- matrix(text, ncol = 3, byrow = TRUE, dimnames = list(NULL, unique(compare$country)))
knitr::kable(data.frame(Factor = unique(compare$label), wide, check.names = FALSE), align = "lrrr")
```



|Factor                       | Germany|   China| Hong Kong|
|:----------------------------|-------:|-------:|---------:|
|Total score                  |    7.12|    5.13|      5.36|
|GDP per person (logarithm)   |   10.73|    9.69|     10.93|
|Social support               |    0.92|    0.79|      0.83|
|Healthy life expectancy      |   72.20|   69.30|     75.91|
|Freedom to make life choices |    0.88|    0.90|      0.83|
|Generosity                   |    0.03|   −0.17|      0.13|
|Perceived corruption         |    0.50| no data|      0.42|
|Positive feelings            |    0.78|    0.86|      0.64|
|Negative feelings            |    0.24|    0.19|      0.20|

Germany and China: values of 2018. Hong Kong: 2017.

- **Total score:** Germany is far ahead. Hong Kong and China are close to each other in the middle.
- **Money and health:** Hong Kong is richer than Germany, and its healthy life expectancy is one of the highest in the world.
- **Freedom to make life choices:** in the latest year, China has the highest value of the three. The first report says that China is "far behind".
  This came from box plots that mix all years. But the values change a lot from year to year, so the order of the three is not stable:


``` r
plot_years(summary$series, c("score", "freedom"), c("Germany", "China", "Hong Kong"))
```

![Total score and freedom to make life choices over the years](figures/02_results_freedom-1.png)

China has no values for freedom from 2014 to 2016. In Hong Kong, the share fell from 92 %
in 2008 to 80 % in 2016. All values are answers of people about their own
freedom, not a measurement of rights. The data have nothing about food.

## Does a country get happier when it gets richer?

Rich countries have higher scores. This does not mean that a country gets happier while it gets richer:


``` r
plot_years(summary$series, c("score", "gdp"), c("Germany", "Afghanistan", "India"))
```

![Total score and GDP per person over the years](figures/02_results_years-1.png)

**India** got much richer, and its score fell. To see whether this is an exception, the correlation of score and GDP over the years is calculated within every country with at
least 8 years of data:


``` r
within <- summary$within
ggplot2::ggplot(within$by_country, ggplot2::aes(x = correlation, fill = correlation < 0)) +
  ggplot2::geom_histogram(breaks = seq(-1, 1, 0.2), color = "white") +
  ggplot2::scale_fill_manual(values = c("TRUE" = ORANGE, "FALSE" = BLUE), labels = c("TRUE" = "negative", "FALSE" = "positive"), name = NULL) +
  ggplot2::labs(x = "Correlation within the country", y = "Countries") + theme_report()
```

![Correlation of total score and GDP over the years, one value per country](figures/02_results_within-1.png)


``` r
chosen <- within$by_country[within$by_country$country %in% c("India", "Afghanistan", "Germany", "China", "Hong Kong", "Finland"), ]
knitr::kable(transform(chosen, correlation = number(correlation)), row.names = FALSE, align = "lrr")
```



|country     | years| correlation|
|:-----------|-----:|-----------:|
|India       |    13|       −0.94|
|Afghanistan |    11|       −0.35|
|Hong Kong   |     9|        0.05|
|Finland     |    11|        0.61|
|Germany     |    13|        0.77|
|China       |    13|        0.79|

In 45 of 131 countries, the correlation is negative; the median is 0.36. India has the lowest of all. A correlation over 8 to
14 years is rough: both values change slowly, so two trends that have nothing to do with each other also give a strong correlation. The numbers only show that
"richer means happier" is a statement about the comparison of countries, not about every country's own way.

**Finland**, the country with the highest score, was not always on its way up. Its score fell from
7.67 (2006) to
7.35 (2011) and rose to
7.86 (2018).

## Are countries with more equal incomes happier?


``` r
gini <- summary$gini
average <- latest_of(data, "gini")
gdp <- latest_of(data, "gdp")
with_gdp <- cor(average$value, gdp$value[match(average$country, gdp$country)], use = "complete.obs")
knitr::kable(data.frame(
  `Gini index` = c("World Bank, average of 2000 to 2016", "Incomes named in the survey, latest value"),
  `Correlation with the total score` = c(interval(gini$correlation), interval(gini$survey$correlation)),
  Countries = c(gini$correlation$countries, gini$survey$correlation$countries), check.names = FALSE), align = "lrr")
```



|Gini index                                | Correlation with the total score| Countries|
|:-----------------------------------------|--------------------------------:|---------:|
|World Bank, average of 2000 to 2016       |           −0.33 (−0.47 to −0.17)|       139|
|Incomes named in the survey, latest value |           −0.40 (−0.52 to −0.26)|       155|

Yes: the more unequal the incomes, the lower the score. The relation is weaker than for money, health and support. Both indices show it. Richer countries also have more equal incomes (correlation of the World
Bank's index and the GDP: −0.36),
so this can be another view of the same difference between rich and poor countries.

## The first report

The run `r03_report` gives the numbers of the report of 2024 from the raw file: correlations of 0.753 (GDP) and
0.506 (freedom) for 151 countries. What was wrong or missing is listed in
[`archive/README.md`](../archive/README.md).

## What this analysis cannot show

- **No causes.** All results are about what goes together.
- **No advice for one person.** An average of a country says little about how one person would live there. The data also do not say how satisfied people are who moved to a country.
- **The time after 2018**, with the pandemic and new wars, is not in the data.
