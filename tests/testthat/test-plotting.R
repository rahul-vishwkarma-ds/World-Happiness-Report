# The figures: which rows they show, and that they are drawn without a warning.

data <- load_data()
metrics <- analyze(data, read_settings("analysis"))
summary <- data_summary(data)

drawn <- function(figure) {
  file <- withr::local_tempfile(fileext = ".png")
  expect_no_warning(save_figure(figure, file, width = 8, height = 4))
  expect_gt(file.size(file), 10000)
}

test_that("correlations: the highest first, and clear if zero is not in the interval", {
  rows <- correlation_rows(metrics)
  expect_equal(rows$label[c(1, 6, 8)], c("GDP per person (logarithm)", "Generosity", "Negative feelings"))
  expect_equal(which(!rows$clear), 6)
  drawn(plot_correlations(metrics))
})

test_that("ranking: ten highest, Germany, ten lowest", {
  rows <- ranking_rows(metrics$ranking)
  expect_equal(rows$rank, c(1:10, 15, 147:156))
  expect_equal(rows$country[c(1, 11, 21)], c("Finland", "Germany", "Afghanistan"))
  expect_equal(rows$text[c(1, 4)], c("7.86", "7.48 (2017)"))
  expect_equal(rows$group[c(1, 11, 21)], c("Highest", "Germany", "Lowest"))
  drawn(plot_ranking(metrics$ranking))
})

test_that("ranking: a country that is already among the ten is not shown twice", {
  ranking <- metrics$ranking
  expect_equal(nrow(ranking_rows(ranking, middle = "Finland")), 20)
})

test_that("three countries: a missing value is written, not drawn at zero", {
  rows <- place_rows(summary$compare)
  expect_equal(nrow(rows), 27)
  expect_equal(levels(rows$label)[9], "Total score")                 # the score at the top
  missing <- rows[is.na(rows$below), ]
  expect_equal(as.character(missing$label), "Perceived corruption")
  expect_equal(missing$text, "China: no data")
  layers <- ggplot2::ggplot_build(plot_places(summary$compare))$data
  points <- layers[[2]]
  expect_equal(nrow(points), 26)
  row <- which(levels(rows$label) == "Perceived corruption")
  expect_setequal(points$colour[points$y == row], c(BLUE, GREEN))
  expect_equal(layers[[3]]$label, "China: no data")
  expect_equal(points$x[points$y == 9 & points$colour == BLUE], 100 * 141 / 155)     # Germany, total score
  drawn(plot_places(summary$compare))
})

test_that("over the years: score and GDP, one line for each country", {
  countries <- c("Germany", "Afghanistan", "India")
  rows <- year_rows(summary$series, c("score", "gdp"), countries)
  expect_equal(levels(rows$measure), c("Total score", "GDP per person (logarithm)"))
  expect_setequal(rows$country, countries)
  expect_false(anyNA(rows$value))
  drawn(plot_years(summary$series, c("score", "gdp"), countries))
  drawn(plot_years(summary$series, c("score", "freedom"), c("Germany", "China", "Hong Kong")))
})
