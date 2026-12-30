# The course file and the latest value of every country.

data <- load_data()
KEYS <- FACTORS$key

#' A small raw table like the file: two countries, two years.
raw_table <- function() {
  raw <- data.frame(Country.name = c("A", "A", "B", "B"), Year = c(2017L, 2018L, 2017L, 2018L),
                    Life.Ladder = c(5, 6, 4, 4.5))
  for (column in FACTORS$column) raw[[column]] <- c(0.1, 0.2, 0.3, 0.4)
  raw[[GINI_COLUMNS[["gini"]]]] <- c(0.3, 0.3, NA, NA)
  raw[[GINI_COLUMNS[["gini_survey"]]]] <- c(0.3, 0.4, NA, 0.5)
  raw
}

#' Three countries with gaps, last year 2018. `gdp` and `freedom` are the only factors with values.
small <- function() {
  table <- data.frame(country = c("A", "A", "A", "B", "B", "C"), year = c(2014L, 2016L, 2018L, 2015L, 2017L, 2013L),
                      score = c(5, 5.5, 6, 6.5, 7, 3))
  for (key in KEYS) table[[key]] <- NA_real_
  table$gdp <- c(8, 9, NA, 10, 11, 7)
  table$freedom <- c(0.5, NA, NA, 0.6, NA, 0.7)
  table$gini <- table$gini_survey <- NA_real_
  table
}
latest <- function(...) latest_values(small(), read_settings("analysis", list(factors = c("gdp", "freedom"), ...)))

test_that("the file has 165 countries from 2005 to 2018, and the score is never missing", {
  expect_identical(names(data), c("country", "year", "score", KEYS, "gini", "gini_survey"))
  expect_equal(nrow(data), 1704)
  expect_length(unique(data$country), 165)
  expect_equal(range(data$year), c(2005, 2018))
  expect_false(anyNA(data$score))
  expect_equal(unname(colSums(is.na(data[KEYS]))), c(28, 13, 28, 29, 82, 96, 19, 13))
  expect_equal(data$score[data$country == "Finland" & data$year == 2018], 7.858, tolerance = 1e-4)
})

test_that("Hong Kong has its short name, the other names are those of the file", {
  expect_true(all(c("Hong Kong", "Taiwan Province of China", "Somaliland region") %in% data$country))
  expect_false(any(grepl("S.A.R.", data$country, fixed = TRUE)))
})

test_that("wrong data stop and are named", {
  changed <- function(column, row, value) {
    raw <- raw_table()
    raw[[column]][row] <- value
    raw
  }
  expect_equal(nrow(check_table(raw_table())), 4)
  expect_error(check_table(raw_table()[-3]), "missing.*Life.Ladder")
  expect_error(check_table(changed("Year", 1, 2018L)), "twice.*A 2018")
  expect_error(check_table(changed("Life.Ladder", 2, 11)), "score.*0 and 10.*A 2018")
  expect_error(check_table(changed("Life.Ladder", 4, NA)), "score.*B 2018")
  expect_error(check_table(changed("Generosity", 3, "high")), "Generosity.*not a number")
  expect_error(check_table(changed("Country.name", 3, " ")), "row 3.*country")
  expect_error(check_table(changed("Year", 1, 2017.5)), "row 1.*year")
  expect_error(check_table(changed(GINI_COLUMNS[["gini"]], 2, 0.4)), "Gini.*A")
})

test_that("a file without semicolons and decimal commas stops", {
  file <- withr::local_tempfile(fileext = ".csv")
  write.csv(raw_table(), file, row.names = FALSE)
  expect_error(load_data(file), "missing")
})

test_that("every factor has its own latest value and its year", {
  values <- latest(max_age = "any")
  expect_identical(values$country, c("B", "A", "C"))
  expect_equal(values$score, c(7, 6, 3))
  expect_equal(values$year, c(2017, 2018, 2013))
  expect_equal(values$gdp, c(11, 9, 7))
  expect_equal(values$gdp_year, c(2017, 2016, 2013))
  expect_equal(values$freedom, c(0.6, 0.5, 0.7))
  expect_equal(values$freedom_year, c(2015, 2014, 2013))
  expect_identical(names(values), c("country", "year", "score", "gdp", "freedom", "gdp_year", "freedom_year"))
})

test_that("older values than allowed are left out, for the score and for every factor", {
  values <- latest(max_age = 3)
  expect_identical(values$country, c("B", "A"))
  expect_equal(values$freedom, c(0.6, NA))
  expect_equal(values$freedom_year, c(2015, NA))
  expect_identical(latest(max_age = 0)$country, "A")
  expect_true(all(is.na(latest(max_age = 0)$gdp)))
})

test_that("with same_year, a factor is only taken from the year of the score", {
  values <- latest(max_age = "any", same_year = TRUE)
  expect_equal(values$gdp, c(11, NA, 7))
  expect_equal(values$gdp_year, c(2017, NA, 2013))
  expect_equal(values$freedom, c(NA, NA, 0.7))
})

test_that("with complete, only countries with all chosen factors stay", {
  expect_identical(latest(max_age = 3, complete = TRUE)$country, "B")
  expect_error(latest(max_age = 0, complete = TRUE), "no country")
})

test_that("three years are the rule of the World Happiness Report: 156 countries", {
  values <- latest_values(data, read_settings("analysis"))
  expect_equal(nrow(values), 156)
  expect_equal(as.vector(table(values$year)), c(3, 1, 16, 136))
  expect_false(is.unsorted(-values$score))
  left_out <- c("Angola", "Belize", "Cuba", "Djibouti", "Guyana", "Oman", "Somaliland region", "Sudan", "Suriname")
  expect_setequal(setdiff(data$country, values$country), left_out)
  expect_equal(nrow(latest_values(data, read_settings("analysis", list(max_age = "any")))), 165)
})
