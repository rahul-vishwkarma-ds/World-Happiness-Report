# Descriptions, checked by hand and with the functions of R.

settings <- function(...) read_settings("analysis", list(...))

#' Countries A, B, ... with one row each in 2018; gdp and support are given, the other factors are missing.
one_year <- function(score, gdp, support = rev(gdp)) {
  table <- data.frame(country = LETTERS[seq_along(score)], year = 2018L, score = score)
  for (key in c(FACTORS$key, "gini", "gini_survey")) table[[key]] <- NA_real_
  table$gdp <- gdp
  table$support <- support
  table
}

test_that("a correlation has the interval of cor.test and ignores countries without a value", {
  x <- c(1, 2, 3, 4, 5, 6, NA, 8)
  y <- c(2, 1, 4, 3, 7, NA, 5, 6)
  both <- !is.na(x) & !is.na(y)
  reference <- cor.test(x[both], y[both], conf.level = 0.9)
  result <- correlate(x, y, level = 0.9)
  expect_equal(result$estimate, unname(reference$estimate))
  expect_equal(c(result$low, result$high), as.vector(reference$conf.int))
  expect_equal(result$countries, 6)
  expect_equal(result$by_ranks, cor(rank(x[both]), rank(y[both])))
})

test_that("too few countries and a factor without differences stop", {
  expect_error(correlate(1:3, c(2, 1, 3), 0.95), "at least 4 countries")
  expect_error(correlate(c(1, 2, 3, 4, NA), c(1, 2, NA, 4, 5), 0.95), "at least 4 countries")
  expect_error(correlate(1:5, rep(2, 5), 0.95), "the same value")
  constant <- one_year(c(3, 4, 5, 6, 7), gdp = rep(9, 5), support = 1:5)
  expect_error(analyze(constant, settings(factors = c("support", "gdp"))), "gdp.*the same value")
})

test_that("the analysis describes score, ranking and correlations of the chosen factors", {
  table <- one_year(score = c(3, 7, 5, 4, 6), gdp = c(1, 5, 2, 3, 4))
  metrics <- analyze(table, settings(factors = c("support", "gdp")))
  expect_equal(metrics$countries, 5)
  expect_equal(metrics$score, list(mean = 5, min = 3, q1 = 4, median = 5, q3 = 6, max = 7))
  expect_equal(metrics$ranking$country, c("B", "E", "C", "D", "A"))
  expect_equal(metrics$ranking$rank, 1:5)
  expect_equal(metrics$correlations$factor, c("gdp", "support"))                  # highest correlation first
  expect_equal(metrics$correlations$label, c("GDP per person (logarithm)", "Social support"))
  expect_equal(metrics$correlations$estimate[1], cor(table$score, table$gdp))
  expect_equal(metrics$between, data.frame(first = "support", second = "gdp", estimate = cor(table$gdp, rev(table$gdp)),
                                           countries = 5))
})

test_that("the same score gives the same rank", {
  metrics <- analyze(one_year(score = c(3, 7, 7, 4, 6), gdp = 1:5), settings(factors = "gdp"))
  expect_equal(metrics$ranking$rank, c(1, 1, 3, 4, 5))
  expect_null(metrics$between)
})

test_that("countries without a value are named, and values older than the score are counted", {
  table <- one_year(score = c(3, 7, 5, 4, 6, 5.5), gdp = c(1, 5, 2, 3, NA, NA))
  earlier <- transform(table[5, ], year = 2016L, gdp = 4)
  metrics <- analyze(rbind(table, earlier), settings(factors = "gdp"))
  expect_equal(unclass(metrics$missing$gdp), "F")
  expect_equal(metrics$correlations$older, 1)
  expect_equal(metrics$correlations$countries, 5)
})

test_that("the correlation over the years is calculated within every country with enough years", {
  years <- 2011:2018
  up <- transform(one_year(score = 1:8, gdp = 1:8), country = "Up", year = years)
  down <- transform(one_year(score = c(8:2, NA), gdp = 1:8), country = "Down", year = years)
  down$score[8] <- 1
  short <- transform(one_year(score = 1:7, gdp = 1:7), country = "Short", year = years[1:7])
  gap <- transform(up, country = "Gap", gdp = c(NA, 2:8))
  result <- within_countries(rbind(up, down, short, gap))
  expect_equal(result$countries, 2)
  expect_equal(result$negative, 1)
  expect_equal(result$median, 0)
  expect_equal(result$by_country, data.frame(country = c("Down", "Up"), years = c(8, 8), correlation = c(-1, 1)))
})

test_that("the place of a country is the share of the other countries with a lower value", {
  table <- one_year(score = c(3, 7, 5, 4, 6), gdp = c(1, 5, 5, 3, NA))
  places <- compare_countries(table, settings(factors = "gdp"), countries = c("B", "E"))
  expect_equal(places$country, c("B", "E", "B", "E"))
  expect_equal(places$measure, c("score", "score", "gdp", "gdp"))
  expect_equal(places$label[c(1, 3)], c("Total score", "GDP per person (logarithm)"))
  expect_equal(places$value, c(7, 6, 5, NA))
  expect_equal(places$below, c(100, 75, 200 / 3, NA))
  expect_error(compare_countries(table, settings(factors = "gdp"), countries = "Atlantis"), "Atlantis")
})

test_that("the countries at both ends are compared by their averages", {
  table <- one_year(score = c(3, 7, 5, 4, 6), gdp = c(1, 5, 2, 3, NA))
  ends <- compare_ends(latest_values(table, settings(factors = "gdp")), settings(factors = "gdp"), each = 2)
  expect_equal(ends, data.frame(factor = "gdp", label = "GDP per person (logarithm)", highest = 5, lowest = 2,
                                all = 2.75))
  expect_equal(analyze(table, settings(factors = "gdp"))$ends$factor, "gdp")
})

test_that("the line of a run has no minus zero", {
  metrics <- list(countries = 9, correlations = data.frame(factor = c("a", "b"), estimate = c(-0.001, -0.5)))
  expect_equal(describe(metrics), "9 countries; a 0.00, b \u22120.50")
})
