# describe.R
# ==========
# Descriptions of the countries: ranking, correlations with intervals, missing values, Gini index, changes over the
# years. Correlations show what goes together, not what is the cause.
#
#     metrics <- analyze(load_data(), read_settings("analysis"))     # everything that depends on the settings
#     metrics$correlations                                           # one row per factor, highest first
#     data_summary(load_data())$within                               # richer and happier within the same country?

THREE_COUNTRIES <- c("Germany", "China", "Hong Kong")
SERIES_COUNTRIES <- c("Germany", "Afghanistan", "India", "Finland", "China", "Hong Kong")
ENOUGH_YEARS <- 8

#' One analysis with the latest values of the countries.
analyze <- function(data, settings) {
  values <- latest_values(data, settings)
  correlations <- lapply(settings$factors, function(key) {
    result <- tryCatch(correlate(values$score, values[[key]], settings$level),
                       error = function(e) stop(key, ": ", conditionMessage(e), call. = FALSE))
    older <- sum(values[[paste0(key, "_year")]] < values$year, na.rm = TRUE)
    data.frame(factor = key, label = label_of(key), result, older = older)
  })
  correlations <- do.call(rbind, correlations)
  correlations <- correlations[order(-correlations$estimate), ]
  rownames(correlations) <- NULL
  list(
    countries = nrow(values), score = quartiles(values$score),
    ranking = data.frame(rank = rank(-values$score, ties.method = "min"), values[c("country", "year", "score")]),
    correlations = correlations, between = correlate_factors(values, settings), ends = compare_ends(values, settings),
    missing = lapply(values[settings$factors], function(value) I(values$country[is.na(value)]))
  )
}

#' Correlation of the countries that have both values, with the interval of cor.test (Fisher's transformation).
#' by_ranks: the correlation of Spearman, which a few unusual countries cannot change much.
correlate <- function(x, y, level) {
  both <- !is.na(x) & !is.na(y)
  x <- x[both]
  y <- y[both]
  if (length(x) < 4) stop("a correlation needs at least 4 countries with both values", call. = FALSE)
  if (length(unique(x)) == 1 || length(unique(y)) == 1) stop("all countries have the same value", call. = FALSE)
  estimate <- stats::cor(x, y)
  margin <- stats::qnorm((1 + level) / 2) / sqrt(length(x) - 3)
  list(estimate = estimate, low = tanh(atanh(estimate) - margin), high = tanh(atanh(estimate) + margin),
       countries = length(x), by_ranks = stats::cor(x, y, method = "spearman"))
}

#' Every pair of the chosen factors; NULL for a single factor.
correlate_factors <- function(values, settings) {
  if (length(settings$factors) < 2) return(NULL)
  pairs <- utils::combn(settings$factors, 2, simplify = FALSE)
  do.call(rbind, lapply(pairs, function(pair) {
    result <- correlate(values[[pair[1]]], values[[pair[2]]], settings$level)
    data.frame(first = pair[1], second = pair[2], result[c("estimate", "countries")])
  }))
}

#' Averages of every factor for the countries with the highest and the lowest scores, and for all countries.
compare_ends <- function(values, settings, each = 10) {
  average <- function(rows) vapply(settings$factors, function(key) mean(rows[[key]], na.rm = TRUE), 0)
  table <- data.frame(factor = settings$factors, label = label_of(settings$factors),
                      highest = average(utils::head(values, each)), lowest = average(utils::tail(values, each)),
                      all = average(values))
  rownames(table) <- NULL
  table
}

quartiles <- function(x) {
  cuts <- stats::quantile(x, names = FALSE)
  list(mean = mean(x), min = cuts[1], q1 = cuts[2], median = cuts[3], q3 = cuts[4], max = cuts[5])
}

label_of <- function(key) FACTORS$label[match(key, FACTORS$key)]

#' Descriptions beside the correlations of a run: gaps, Gini index, changes over the years, three countries. The settings
#' are used for the three countries (latest values) and for the intervals of the Gini index.
data_summary <- function(data, settings = read_settings("analysis")) {
  missing <- lapply(data[FACTORS$key], function(values) sum(is.na(values)))
  rows <- data$country %in% SERIES_COUNTRIES
  series <- data[rows, c("country", "year", "score", "gdp", "freedom")]
  series <- series[order(match(series$country, SERIES_COUNTRIES), series$year), ]
  rownames(series) <- NULL
  list(rows = nrow(data), countries = length(unique(data$country)), years = range(data$year),
       countries_per_year = as.list(table(data$year)), missing_values = missing, gini = describe_gini(data, settings),
       within = within_countries(data), compare = compare_countries(data, settings, THREE_COUNTRIES), series = series)
}

#' Both Gini indices and their correlation with the score. `correlation`: average of the World Bank and the latest score
#' of any year, so that all countries with an average are in. `survey`: latest values within the usual limit.
describe_gini <- function(data, settings) {
  average <- latest_of(data, "gini")
  average <- average[order(average$value, average$country), ]
  table_of <- function(rows) data.frame(country = rows$country, gini = rows$value)
  score <- latest_of(data, "score")
  recent <- latest_of(data, "score", first_year(data, settings))
  survey <- latest_of(data, "gini_survey", first_year(data, settings))
  look_up <- function(table, countries) table$value[match(countries, table$country)]
  c(list(countries = nrow(average)), quartiles(average$value),
    list(germany = look_up(average, "Germany"), lowest = table_of(utils::head(average, 10)),
         highest = table_of(utils::tail(average, 10)[10:1, ]),
         correlation = correlate(look_up(score, average$country), average$value, settings$level),
         survey = list(correlation = correlate(recent$value, look_up(survey, recent$country), settings$level),
                       with_average = correlate(look_up(survey, average$country), average$value, settings$level))))
}

#' Correlation of score and GDP over the years, for every country with at least `years` years with both.
within_countries <- function(data, years = ENOUGH_YEARS) {
  data <- data[!is.na(data$score) & !is.na(data$gdp), ]
  groups <- split(data, data$country)
  groups <- groups[vapply(groups, nrow, 0L) >= years]
  by_country <- data.frame(country = names(groups), years = vapply(groups, nrow, 0L),
                           correlation = vapply(groups, function(rows) stats::cor(rows$score, rows$gdp), 0))
  by_country <- by_country[order(by_country$correlation), ]
  rownames(by_country) <- NULL
  list(countries = nrow(by_country), negative = sum(by_country$correlation < 0),
       median = stats::median(by_country$correlation), by_country = by_country)
}

#' Score and factors of a few countries. below: percent of the other countries that have a lower value.
compare_countries <- function(data, settings, countries) {
  values <- latest_values(data, settings)
  unknown <- setdiff(countries, values$country)
  if (length(unknown) > 0) stop("no latest score for ", toString(unknown), call. = FALSE)
  rows <- lapply(c("score", settings$factors), function(measure) {
    all <- values[[measure]]
    years <- if (measure == "score") values$year else values[[paste0(measure, "_year")]]
    chosen <- match(countries, values$country)
    lower <- vapply(all[chosen], function(value) sum(all < value, na.rm = TRUE), 0)
    data.frame(country = countries, measure = measure,
               label = if (measure == "score") "Total score" else label_of(measure), value = all[chosen],
               year = years[chosen], below = 100 * lower / (sum(!is.na(all)) - 1))
  })
  rows <- do.call(rbind, rows)
  rows$below[is.na(rows$value)] <- NA
  rows
}
