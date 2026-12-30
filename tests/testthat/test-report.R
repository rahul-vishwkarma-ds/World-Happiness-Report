# The report is made from the records, and the README has the same numbers as the records.

report_file <- function(ending) file.path(project_root(), "report/01_happiness", paste0("01_happiness_report.", ending))
read_text <- function(path) paste(readLines(path, encoding = "UTF-8"), collapse = "\n")
one_line <- function(text) gsub("\\s+", " ", gsub("**", "", text, fixed = TRUE))
experiment <- file.path(read_settings("paths")$experiments, "01_happiness")
main <- read_run(file.path(experiment, "r01_three_years"))$metrics
summary <- read_json(file.path(experiment, "data_summary.json"))
readme <- read_text(file.path(project_root(), "README.md"))
report <- read_text(report_file("md"))
results <- sub("\n### Changes.*", "", sub(".*\n## Results\n", "", readme))
# the cells of the row that starts with this name
table_row <- function(text, name) {
  lines <- gsub("*", "", strsplit(text, "\n")[[1]], fixed = TRUE)
  row <- lines[startsWith(lines, paste0("| ", name, " |"))]
  trimws(strsplit(row, "|", fixed = TRUE)[[1]])[-1]
}
score_of <- function(country) number(main$ranking$score[main$ranking$country == country])
in_year <- function(country, year) {
  number(summary$series$score[summary$series$country == country & summary$series$year == year])
}

test_that("plain text becomes LaTeX", {
  expect_equal(to_tex("**a** 5 %"), "\\textbf{a} 5\\,\\%")
  expect_equal(to_tex("p = 0.003"), "p~=~0.003")
  expect_equal(to_tex("A & B"), "A \\& B")
  expect_equal(to_tex("\u22124.6, a \u2013 b"), "$-$4.6, a -- b")
})

test_that("a block looks the same in both formats", {
  table <- block_table(c("Run", "r"), list(c("main", "0.5 %")), note = "A note.")
  expect_equal(as_markdown(list(table)), "| Run | r |\n| --- | ---: |\n| main | 0.5 % |\n\nA note.\n")
  expect_match(as_latex(list(table)), "main & 0.5\\,\\% \\\\", fixed = TRUE)
  findings <- block_findings(list(c("Title.", "Text.")))
  expect_equal(as_markdown(list(findings)), "**Title.** Text.\n")
})

test_that("the committed report is made from the committed records", {
  blocks <- report_blocks(experiment)
  expect_equal(paste0(report, "\n"), as_markdown(blocks))
  expect_equal(paste0(read_text(report_file("tex")), "\n"), as_latex(blocks))
})

test_that("every number with a decimal point in the results of the README is in the report", {
  numbers <- function(text) unique(regmatches(text, gregexpr("[0-9]+\\.[0-9]+", text))[[1]])
  expect_gt(length(numbers(results)), 30)
  expect_equal(setdiff(numbers(results), numbers(report)), character(0))
})

test_that("the table of README and report has the averages and correlations of the main run", {
  for (key in FACTORS$key) {
    ends <- main$ends[main$ends$factor == key, ]
    correlation <- main$correlations[main$correlations$factor == key, ]
    germany <- summary$compare$value[summary$compare$country == "Germany" & summary$compare$measure == key]
    name <- sub(" (logarithm)", "", ends$label, fixed = TRUE)
    expected <- c(name, with_unit(c(ends$highest, germany, ends$lowest), key), interval(correlation))
    expect_equal(table_row(readme, name), expected, info = key)
    expect_equal(table_row(report, name), expected, info = key)
  }
})

test_that("the sentences of the README have the numbers of the records", {
  runs <- lapply(c("r02_all_countries", "r03_report"), function(run) read_run(file.path(experiment, run))$metrics)
  within <- summary$within
  gini <- summary$gini
  germany <- main$ranking$rank[main$ranking$country == "Germany"]
  used <- range(main$correlations$countries)
  health <- main$between$estimate[main$between$first == "gdp" & main$between$second == "health"]
  latest <- function(measure) summary$compare[summary$compare$measure == measure, ]
  highest <- function(measure) latest(measure)$country[which.max(latest(measure)$value)]
  change <- main$correlations$estimate - runs[[1]]$correlations$estimate[match(main$correlations$factor,
                                                                               runs[[1]]$correlations$factor)]
  scores <- function(countries) paste0(countries, " (", vapply(countries, score_of, ""), ")")
  sentences <- c(
    paste(and_list(main$ranking$country[1:3]), "have the highest scores."),
    paste0("Highest scores: ", and_list(scores(main$ranking$country[1:3])), "."),
    paste0("Lowest: ", and_list(scores(rev(main$ranking$country)[1:3])), "."),
    paste0("Germany is number ", germany, " of ", main$countries, " with ", score_of("Germany"), "."),
    paste("only", germany - 1, "countries have a higher score"),
    paste("latest ones from 2015 to 2018, for", main$countries, "countries; each correlation uses the", used[1], "to", used[2]),
    paste0("a longer healthy life (correlation ", number(health), ")"),
    paste0("from ", in_year("India", 2006), " (2006) to ", in_year("India", 2018), " (2018)"),
    paste("In", within$negative, "of", within$countries, "countries with at least", ENOUGH_YEARS, "years of data"),
    paste(highest("score"), "has the highest score."),
    paste(highest("gdp"), "is richer, and people live longer in good health there."),
    paste("In the latest year,", highest("freedom"), "has the highest value of the three."),
    paste0("correlation ", interval(gini$correlation), ", ", gini$correlation$countries, " countries"),
    paste0("from ", number(gini$min, 3), " (", gini$lowest$country[1], ") to ", number(gini$max, 3), " (", gini$highest$country[1], ")"),
    paste("not true:", gini$countries, "of", summary$countries, "have one"),
    paste(length(main$missing$corruption), "of", main$countries, "countries have no recent value for corruption"),
    paste("No correlation changes by more than", number(ceiling(100 * max(abs(change))) / 100)),
    paste0("fell from ", in_year("Finland", 2006), " (2006) to ", in_year("Finland", 2011), " (2011) and rose to ",
           in_year("Finland", 2018), " (2018)"),
    paste0(format(summary$rows, big.mark = ","), " rows, ", summary$countries, " countries, ", summary$years[1], " to ", summary$years[2]),
    paste0("any year: ", runs[[1]]$countries, " countries"),
    paste0("year of the score: ", runs[[2]]$countries, " countries"))
  text <- one_line(readme)
  for (sentence in sentences) expect_match(text, paste0(" ", sentence), fixed = TRUE)
  expect_equal(highest("health"), highest("gdp"))
})

test_that("README and report say how the GDP is averaged and how many countries are used", {
  for (text in one_line(c(readme, report))) {
    expect_match(text, "GDP is averaged on the logarithmic scale", fixed = TRUE)
    expect_match(text, "148 to 155", fixed = TRUE)
  }
})

test_that("neither text claims a cause or says something about food", {
  for (text in one_line(c(results, report))) {
    expect_match(text, "not (show|say)( that)?[^.]*cause", ignore.case = TRUE)
    expect_no_match(text, "makes? (people|countries|them) happ|leads? to|because of (money|freedom|gdp|support)", ignore.case = TRUE)
  }
  expect_no_match(results, "food")
})
