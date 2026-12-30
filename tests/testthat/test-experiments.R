# The plan, the run folders and the scripts.

plan_folder <- file.path(project_root(), "experiments", "01_happiness")
plan <- read_plan(plan_folder)

times <- function(folder) {
  files <- list.files(folder, recursive = TRUE, full.names = TRUE)
  stats::setNames(tools::md5sum(files), files)
}
small_plan <- function(...) {
  folder <- withr::local_tempdir(.local_envir = parent.frame())
  writeLines(c("statement: s", "runs:", ...), file.path(folder, "hypothesis.yaml"))
  read_plan(folder)
}

test_that("the plan has the main result, all countries, and the report", {
  expect_named(plan$runs, c("r01_three_years", "r02_all_countries", "r03_report"))
  expect_match(plan$statement, "In happier countries")
  expect_identical(plan$runs$r01_three_years, read_settings("analysis"))
  expect_identical(plan$runs$r02_all_countries, read_settings("analysis", list(max_age = "any")))
  expect_identical(plan$runs$r03_report$factors, c("gdp", "freedom"))
  expect_true(plan$runs$r03_report$complete && plan$runs$r03_report$same_year)
})

test_that("a plan with a wrong label or an unknown key stops", {
  expect_error(small_plan("  main: {max_age: any}"), "r01_name.*main")
  folder <- withr::local_tempdir()
  writeLines(c("statement: s", "seed: 1", "runs: {r01_a: {}}"), file.path(folder, "hypothesis.yaml"))
  expect_error(read_plan(folder), "seed")
})

test_that("a plan runs completely, and a second time changes nothing", {
  small <- small_plan("  r01_a: {}", "  r02_b: {max_age: any}")
  out <- withr::local_tempdir()
  expect_message(run_plan(small, out), "r02_b")
  expect_true(all(is_finished(file.path(out, c("r01_a", "r02_b")))))
  expect_true(file.exists(file.path(out, "data_summary.json")))
  before <- times(out)
  expect_message(run_plan(small, out), "nothing to do")
  expect_identical(times(out), before)
})

test_that("a run records settings, results, data, code and versions", {
  folder <- file.path(withr::local_tempdir(), "r01_a")
  metrics <- run_analysis(folder, read_settings("analysis", list(max_age = "any", factors = c("gdp", "freedom"))))
  run <- read_run(folder)
  expect_identical(run$settings$factors, c("gdp", "freedom"))
  expect_identical(run$settings$max_age, "any")
  expect_equal(run$metrics$countries, 165)
  expect_equal(run$metrics$ranking, metrics$ranking)
  expect_equal(run$metrics$correlations, metrics$correlations)
  expect_equal(run$metrics$missing$gdp, unclass(metrics$missing$gdp))
  expect_equal(run$info$data, list("data/raw/Happiness.csv" = unname(tools::md5sum(read_settings("paths")$data))))
  expect_match(run$info$git, "^[0-9a-f]{7,}(-dirty)?$|^unknown$")
  expect_true(all(c("R", "ggplot2", "jsonlite", "yaml") %in% names(run$info$versions)))
  expect_true(file.exists(file.path(folder, "correlations.png")))
})

test_that("a run with one factor can be written and read", {
  folder <- file.path(withr::local_tempdir(), "r01_a")
  run_analysis(folder, read_settings("analysis", list(factors = "generosity")))
  expect_equal(read_run(folder)$metrics$correlations$factor, "generosity")
})

test_that("results with other settings stop the plan and are not overwritten", {
  small <- small_plan("  r01_a: {}")
  run_analysis(file.path(small$folder, "r01_a"), read_settings("analysis", list(factors = c("gdp", "freedom"))))
  before <- times(small$folder)
  expect_error(run_plan(small), "r01_a.*factors is gdp, freedom, but the plan has gdp, support, health")
  expect_identical(times(small$folder), before)
})

test_that("results from other data stop the plan", {
  small <- small_plan("  r01_a: {}")
  folder <- file.path(small$folder, "r01_a")
  run_analysis(folder, small$runs$r01_a)
  changed <- read_json(file.path(folder, "run_info.json"))
  changed$data[["data/raw/Happiness.csv"]] <- "0"
  write_json(changed, file.path(folder, "run_info.json"))
  expect_error(run_plan(small), "r01_a.*other data.*Happiness.csv")
})

test_that("the data summary belongs to the first run of the plan and records its settings and data", {
  small <- small_plan("  r01_a: {max_age: 1, level: 0.8}")
  suppressMessages(run_plan(small))
  summary <- read_json(file.path(small$folder, "data_summary.json"))
  expect_equal(summary$settings, unclass(small$runs$r01_a))
  expect_named(summary$data, "data/raw/Happiness.csv")
  expected <- data_summary(load_data(), small$runs$r01_a)
  expect_equal(summary$gini$correlation, expected$gini$correlation)
  expect_equal(max(summary$compare$year, na.rm = TRUE) - min(summary$compare$year, na.rm = TRUE), 1)
})

test_that("a summary with other settings or data stops the plan and is not overwritten", {
  first <- small_plan("  r01_a: {}")
  suppressMessages(run_plan(first))
  file <- file.path(first$folder, "data_summary.json")
  original <- read_json(file)
  longer <- first
  longer$runs$r02_b <- read_settings("analysis", list(max_age = "any"))
  before <- times(first$folder)

  other <- original
  other$settings$level <- 0.8
  write_json(other, file)
  expect_error(run_plan(longer), "data_summary.json.*level is 0.8, but the plan has 0.95")
  other <- original
  other$data[[1]] <- "0"
  write_json(other, file)
  expect_error(run_plan(longer), "data_summary.json.*other data")

  write_json(original, file)
  suppressMessages(run_plan(longer))
  expect_identical(times(first$folder)[names(before)], before)
})

test_that("a run that was stopped halfway is repeated", {
  small <- small_plan("  r01_a: {}")
  folder <- file.path(small$folder, "r01_a")
  run_analysis(folder, small$runs$r01_a)
  file.remove(file.path(folder, "run_info.json"))
  expect_false(is_finished(folder))
  expect_message(run_plan(small), "r01_a")
  expect_true(is_finished(folder))
})

test_that("a dry run only says what it would do", {
  out <- withr::local_tempdir()
  expect_message(run_plan(plan, out, dry_run = TRUE), "would run r01_three_years")
  expect_identical(list.files(out), character())
})

test_that("a new run gets the next free number, and a name that is no folder name stops", {
  base <- withr::local_tempdir()
  expect_identical(basename(next_run_folder(base, "strict")), "r01_strict")
  dir.create(file.path(base, "r07_other"))
  expect_identical(basename(next_run_folder(base, "strict")), "r08_strict")
  expect_error(next_run_folder(base, "a/b"), "a/b.*letters, digits")
  expect_error(next_run_folder(base, ""), "letters, digits")
})

test_that("arguments of the scripts are read, and unknown or incomplete ones stop", {
  args <- read_arguments(c("plan", "--out", "x", "--set", "a=1", "--set", "b=2", "--dry-run"),
                         values = c("out", "set"), flags = "dry-run")
  expect_identical(args, list(positional = "plan", out = "x", set = c("a=1", "b=2"), "dry-run" = TRUE))
  expect_error(read_arguments("--ouy", values = "out"), "--ouy.*--out")
  expect_error(read_arguments("--out", values = "out"), "--out needs a value")
  expect_error(read_arguments(c("--out", "--dry-run"), values = "out", flags = "dry-run"), "--out needs a value")
})

test_that("the committed results are those of the current code and data", {
  out <- withr::local_tempdir()
  suppressMessages(run_plan(plan, out))
  for (file in c("data_summary.json", file.path(names(plan$runs), "metrics.json"))) {
    expect_equal(read_json(file.path(plan_folder, file)), read_json(file.path(out, file)), tolerance = 1e-10)
  }
})

test_that("the scripts work from the command line", {
  withr::local_dir(project_root())
  out <- withr::local_tempdir()
  output <- system2("Rscript", c("scripts/run_hypothesis.R", "experiments/01_happiness", "--out", out, "--dry-run"),
                    stdout = TRUE, stderr = TRUE)
  expect_match(paste(output, collapse = "\n"), "would run r02_all_countries")
  expect_identical(list.files(out), character())
})
