# The YAML files and the settings made from them.

ALL <- c("gdp", "support", "health", "freedom", "generosity", "corruption", "positive", "negative")

test_that("the default analysis has all eight factors and values that are at most three years old", {
  settings <- read_settings("analysis")
  expect_equal(settings$max_age, 3)
  expect_identical(settings$same_year, FALSE)
  expect_identical(settings$factors, ALL)
  expect_identical(settings$complete, FALSE)
  expect_identical(settings$level, 0.95)
})

test_that("changes replace the values of the file", {
  settings <- read_settings("analysis", list(max_age = "any", factors = c("gdp", "freedom")))
  expect_identical(settings$max_age, "any")
  expect_identical(settings$factors, c("gdp", "freedom"))
  expect_identical(settings$level, 0.95)
})

test_that("written settings are read back unchanged, also a single factor", {
  file <- withr::local_tempfile(fileext = ".yaml")
  for (changes in list(list(), list(max_age = "any", complete = TRUE), list(factors = "gdp", max_age = 0))) {
    settings <- read_settings("analysis", changes)
    write_settings(settings, file)
    expect_identical(read_settings("analysis", path = file), settings)
  }
})

test_that("unknown and missing keys stop and are named", {
  expect_error(read_settings("analysis", list(max_agee = 3)), "unknown.*max_agee")
  file <- withr::local_tempfile(lines = "level: 0.95")
  expect_error(read_settings("analysis", path = file), "missing.*max_age")
})

test_that("values that make no sense stop and name the possible ones", {
  for (wrong in list(-1, 1.5, "old", TRUE, c(1, 2))) {
    expect_error(read_settings("analysis", list(max_age = wrong)), "max_age.*whole number of years.*any")
  }
  expect_error(read_settings("analysis", list(same_year = "maybe")), "same_year.*true or false")
  expect_error(read_settings("analysis", list(complete = 1)), "complete.*true or false")
  expect_error(read_settings("analysis", list(factors = c("gdp", "money"))), "money.*gdp, support, health")
  expect_error(read_settings("analysis", list(factors = character())), "factors.*at least one")
  expect_error(read_settings("analysis", list(factors = c("gdp", "gdp"))), "gdp.*twice")
  expect_error(read_settings("analysis", list(level = 95)), "level.*between 0 and 1")
})

test_that("settings cannot be changed after they are read", {
  settings <- read_settings("analysis")
  expect_error(settings$max_age <- 10, "read-only")
  expect_error(settings[["max_age"]] <- 10, "read-only")
})

test_that("paths are absolute, from any folder of the project", {
  expect_true(file.exists(read_settings("paths")$data))
  withr::local_dir(file.path(project_root(), "docs"))
  expect_true(file.exists(read_settings("paths")$data))
})

test_that("a folder outside the project is an error that says what to do", {
  withr::local_dir(withr::local_tempdir())
  expect_error(project_root(), "inside the project folder")
})

test_that("KEY=VALUE is read as YAML", {
  expect_identical(parse_changes(c("max_age=any", "level=0.9")), list(max_age = "any", level = 0.9))
  expect_identical(parse_changes("factors=[gdp, freedom]"), list(factors = c("gdp", "freedom")))
  expect_identical(parse_changes("complete=true"), list(complete = TRUE))
  expect_identical(parse_changes(NULL), list())
  expect_error(parse_changes("level"), "KEY=VALUE")
  expect_error(parse_changes("max_age="), "max_age has no value")
  expect_error(parse_changes("max_age=null"), "has no value")
})

test_that("the lock file has every package that DESCRIPTION names, also those for tests and notebooks", {
  fields <- read.dcf(file.path(project_root(), "DESCRIPTION"), c("Imports", "Suggests"))
  packages <- trimws(unlist(strsplit(fields, ",")))
  locked <- names(jsonlite::read_json(file.path(project_root(), "renv.lock"))$Packages)
  expect_equal(setdiff(packages, locked), character(0))
})
