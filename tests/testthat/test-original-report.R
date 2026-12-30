# The numbers of the first report (archive/output/Report_Project_1_..._corrected.pdf), and those of the main result.

data <- load_data()
result <- function(...) analyze(data, read_settings("analysis", list(...)))
main <- result()
everyone <- result(max_age = "any")
summary <- data_summary(data)
row <- function(table, key) table[table$factor == key, ]

test_that("report, table 1: the score of all 165 countries", {
  expect_equal(everyone$countries, 165)
  expect_equal(round(unlist(everyone$score), 3),
               c(mean = 5.461, min = 2.694, q1 = 4.659, median = 5.472, q3 = 6.235, max = 7.858))
})

test_that("report: the correlations with GDP and freedom, from 151 countries with both in the year of the score", {
  report <- result(max_age = "any", same_year = TRUE, factors = c("gdp", "freedom"), complete = TRUE)
  expect_equal(report$countries, 151)
  expect_equal(round(report$correlations$estimate, 3), c(0.753, 0.506))
  expect_equal(report$correlations$countries, c(151, 151))
})

test_that("report: the Gini index of 139 countries", {
  gini <- summary$gini
  expect_equal(gini$countries, 139)
  expect_equal(round(unlist(gini[c("min", "q1", "median", "q3", "max")]), 3),
               c(min = 0.211, q1 = 0.326, median = 0.380, q3 = 0.435, max = 0.626))
  expect_equal(gini$lowest$country[1], "Azerbaijan")
  expect_equal(gini$highest$country[1:3], c("Botswana", "South Africa", "Namibia"))
  expect_equal(round(gini$germany, 3), 0.306)
})

test_that("main result: 156 countries, Finland first, Afghanistan last, Germany number 15", {
  expect_equal(main$countries, 156)
  expect_equal(head(main$ranking$country, 5), c("Finland", "Denmark", "Switzerland", "Iceland", "Netherlands"))
  expect_equal(tail(main$ranking$country, 3), c("Yemen", "South Sudan", "Afghanistan"))
  rank_of <- function(name) main$ranking$rank[main$ranking$country == name]
  expect_equal(sapply(c("Germany", "Hong Kong", "China", "India"), rank_of, USE.NAMES = FALSE), c(15, 83, 98, 143))
})

test_that("main result: the eight correlations with their intervals", {
  expected <- data.frame(
    factor = c("gdp", "health", "support", "freedom", "positive", "generosity", "corruption", "negative"),
    estimate = c(0.7643, 0.7591, 0.7332, 0.5593, 0.4797, -0.0030, -0.3820, -0.5005),
    low = c(0.6890, 0.6824, 0.6508, 0.4405, 0.3484, -0.1627, -0.5118, -0.6100),
    high = c(0.8233, 0.8193, 0.7986, 0.6589, 0.5925, 0.1568, -0.2352, -0.3722),
    countries = c(152, 152, 155, 155, 155, 151, 148, 155))
  expect_equal(main$correlations$factor, expected$factor)
  for (column in names(expected)[-1]) {
    expect_equal(main$correlations[[column]], expected[[column]], tolerance = 1e-3, info = column)
  }
  expect_equal(row(main$correlations, "gdp")$older, 8)
  expect_equal(round(row(main$correlations, "corruption")$by_ranks, 2), -0.20)
})

test_that("with all 165 countries, no correlation changes by more than 0.03", {
  rows <- match(main$correlations$factor, everyone$correlations$factor)
  expect_lt(max(abs(main$correlations$estimate - everyone$correlations$estimate[rows])), 0.03)
})

test_that("the factors are strongly related to each other", {
  pair <- main$between[main$between$first == "gdp" & main$between$second == "health", ]
  expect_equal(round(pair$estimate, 2), 0.85)
  expect_equal(nrow(main$between), 28)
})

test_that("corruption is missing for eight countries, among them China", {
  expect_setequal(main$missing$corruption, c("Bahrain", "China", "Jordan", "Kuwait", "Qatar", "Saudi Arabia",
                                             "Turkmenistan", "United Arab Emirates"))
  expect_equal(unlist(summary$missing_values),
               c(gdp = 28, support = 13, health = 28, freedom = 29, generosity = 82, corruption = 96,
                 positive = 19, negative = 13))
})

test_that("over the years, richer is not always happier: India, and 45 of 131 countries", {
  within <- summary$within
  expect_equal(c(within$negative, within$countries), c(45, 131))
  expect_equal(round(within$median, 2), 0.36)
  expect_equal(round(within$by_country$correlation[within$by_country$country == "India"], 2), -0.94)
})

test_that("countries with more equal incomes have higher scores, with both indices", {
  gini <- summary$gini
  expect_equal(round(unlist(gini$correlation[c("estimate", "low", "high")]), 2),
               c(estimate = -0.33, low = -0.47, high = -0.17))
  expect_equal(gini$survey$correlation$countries, 155)
  expect_equal(round(gini$survey$correlation$estimate, 2), -0.40)
})

test_that("China has the highest freedom of the three countries, and no value for corruption", {
  value <- function(country, measure) {
    summary$compare$value[summary$compare$country == country & summary$compare$measure == measure]
  }
  expect_equal(round(sapply(c("China", "Germany", "Hong Kong"), value, "freedom"), 3),
               c(China = 0.895, Germany = 0.877, "Hong Kong" = 0.831))
  expect_true(is.na(value("China", "corruption")))
  expect_equal(nrow(summary$compare), 27)
})
