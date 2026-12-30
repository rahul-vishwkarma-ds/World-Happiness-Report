# data.R
# ======
# From the course file to one row per country, with the latest value of every factor.
#
#     data <- load_data()                                            # one row per country and year
#     values <- latest_values(data, read_settings("analysis"))       # one row per country, highest score first
#     values[1, c("country", "score", "year", "gdp", "gdp_year")]    # Finland 7.86 2018 10.64 2018

#' The eight factors that may go together with the score: short name, column of the file, label.
FACTORS <- data.frame(
  key = c("gdp", "support", "health", "freedom", "generosity", "corruption", "positive", "negative"),
  column = c("Log.GDP.per.capita", "Social.support", "Healthy.life.expectancy.at.birth",
             "Freedom.to.make.life.choices", "Generosity", "Perceptions.of.corruption", "Positive.affect",
             "Negative.affect"),
  label = c("GDP per person (logarithm)", "Social support", "Healthy life expectancy",
            "Freedom to make life choices", "Generosity", "Perceived corruption", "Positive feelings",
            "Negative feelings")
)

#' Two Gini indices of incomes: of the World Bank (one average per country, 2000 to 2016), and from the incomes that
#' people reported in the survey (one value per country and year).
GINI_COLUMNS <- c(gini = "GINI.index..World.Bank.estimate...average.2000.16",
                  gini_survey = "gini.of.household.income.reported.in.Gallup..by.wp5.year")

SHORT_NAMES <- c("Hong Kong S.A.R. of China" = "Hong Kong")

#' One row per country and year: country, year, score, the eight factors, gini, gini_survey.
load_data <- function(path = read_settings("paths")$data) {
  check_table(utils::read.csv2(path, fileEncoding = "UTF-8-BOM"))
}

#' Short names for the columns; everything that cannot be right stops.
check_table <- function(raw) {
  columns <- c(country = "Country.name", year = "Year", score = "Life.Ladder",
               stats::setNames(FACTORS$column, FACTORS$key), GINI_COLUMNS)
  missing <- setdiff(columns, names(raw))
  if (length(missing) > 0) stop("the data have missing columns: ", toString(missing), call. = FALSE)
  data <- stats::setNames(raw[columns], names(columns))
  for (name in names(columns)[-1]) {
    if (!is.numeric(data[[name]]) && !all(is.na(data[[name]]))) {
      stop("the column ", columns[[name]], " has a value that is not a number", call. = FALSE)
    }
  }
  no_name <- which(is.na(data$country) | trimws(data$country) == "")
  if (length(no_name) > 0) stop("row ", toString(no_name), " has no country", call. = FALSE)
  no_year <- which(is.na(data$year) | data$year != round(data$year))
  if (length(no_year) > 0) stop("row ", toString(no_year), " has no whole number as its year", call. = FALSE)
  rows <- paste(data$country, data$year)
  if (anyDuplicated(rows)) stop("twice in the data: ", toString(rows[duplicated(rows)]), call. = FALSE)
  wrong <- is.na(data$score) | data$score < 0 | data$score > 10
  if (any(wrong)) stop("the score must be between 0 and 10: ", toString(rows[wrong]), call. = FALSE)
  indices <- unique(data[!is.na(data$gini), c("country", "gini")])
  if (anyDuplicated(indices$country)) {
    stop("more than one average Gini index: ", toString(indices$country[duplicated(indices$country)]), call. = FALSE)
  }
  short <- data$country %in% names(SHORT_NAMES)
  data$country[short] <- SHORT_NAMES[data$country[short]]
  data
}

#' The newest row of every country that has a value in `column`: country, year, value.
latest_of <- function(data, column, from = -Inf) {
  rows <- data[!is.na(data[[column]]) & data$year >= from, c("country", "year", column)]
  rows <- rows[order(rows$country, -rows$year), ]
  stats::setNames(rows[!duplicated(rows$country), ], c("country", "year", "value"))
}

#' One row per country, highest score first: the latest score with its year, and the latest value of every chosen
#' factor with its year (<factor>_year). No value within the limits of the settings: NA.
latest_values <- function(data, settings) {
  from <- first_year(data, settings)
  scores <- latest_of(data, "score", from)
  values <- data.frame(country = scores$country, year = scores$year, score = scores$value)
  years <- list()
  for (key in settings$factors) {
    rows <- latest_of(data, key, from)
    if (settings$same_year) rows <- rows[rows$year == values$year[match(rows$country, values$country)], ]
    position <- match(values$country, rows$country)
    values[[key]] <- rows$value[position]
    years[[paste0(key, "_year")]] <- rows$year[position]
  }
  values <- cbind(values, as.data.frame(years))
  if (settings$complete) values <- values[stats::complete.cases(values[settings$factors]), ]
  if (nrow(values) == 0) stop("no country has values for all chosen factors", call. = FALSE)
  values <- values[order(-values$score, values$country), ]
  rownames(values) <- NULL
  values
}

#' The oldest year that is allowed, counted from the last year of the data.
first_year <- function(data, settings) {
  if (identical(settings$max_age, "any")) min(data$year) else max(data$year) - settings$max_age
}
