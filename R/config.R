# config.R
# ========
# Settings live in configs/*.yaml. Each file is read into one read-only object:
#
#     settings <- read_settings("analysis")                      # configs/analysis.yaml
#     settings$max_age                                           # 3
#     read_settings("analysis", list(max_age = "any"))           # with a change
#     read_settings("analysis", parse_changes("level=0.9"))      # with a change from the command line

SETTING_KEYS <- list(
  paths = c("data", "experiments", "figures"),
  analysis = c("max_age", "same_year", "factors", "complete", "level")
)

#' The project folder: the next folder upwards with the DESCRIPTION of this package.
project_root <- function() {
  folder <- normalizePath(getwd())
  repeat {
    description <- file.path(folder, "DESCRIPTION")
    if (file.exists(description) && read.dcf(description, "Package")[1] == "happinessfactors") {
      return(folder)
    }
    if (dirname(folder) == folder) {
      stop("start R inside the project folder: no DESCRIPTION of happinessfactors found above ", getwd(), call. = FALSE)
    }
    folder <- dirname(folder)
  }
}

#' Read configs/<section>.yaml, or another file with the same keys. `changes` replace its values.
#' Unknown keys (typos), missing keys and impossible values are errors.
read_settings <- function(section, changes = list(), path = NULL) {
  if (is.null(path)) path <- file.path(project_root(), "configs", paste0(section, ".yaml"))
  values <- yaml::read_yaml(path)
  values[names(changes)] <- changes
  keys <- SETTING_KEYS[[section]]
  unknown <- setdiff(names(values), keys)
  missing <- setdiff(keys, names(values))
  if (length(unknown) > 0) stop(path, ": unknown settings: ", toString(unknown), call. = FALSE)
  if (length(missing) > 0) stop(path, ": missing settings: ", toString(missing), call. = FALSE)
  values <- switch(section, paths = absolute_paths(values[keys]), analysis = check_analysis(values[keys]))
  structure(values, class = "settings")
}

absolute_paths <- function(paths) {
  relative <- !startsWith(unlist(paths), "/")
  paths[relative] <- file.path(project_root(), paths[relative])
  paths
}

check_analysis <- function(values) {
  if (is_whole_number(values$max_age)) {
    values$max_age <- as.integer(values$max_age)
  } else if (!identical(values$max_age, "any")) {
    stop("max_age must be a whole number of years, 0 or more, or any", call. = FALSE)
  }
  for (key in c("same_year", "complete")) {
    if (!isTRUE(values[[key]]) && !isFALSE(values[[key]])) stop(key, " must be true or false", call. = FALSE)
  }
  values$factors <- check_factors(as.character(unlist(values$factors)))
  level <- values$level
  if (!is.numeric(level) || length(level) != 1 || level <= 0 || level >= 1) {
    stop("level must be a number between 0 and 1", call. = FALSE)
  }
  values
}

is_whole_number <- function(x) is.numeric(x) && length(x) == 1 && is.finite(x) && x >= 0 && x == round(x)

check_factors <- function(factors) {
  unknown <- setdiff(factors, FACTORS$key)
  if (length(factors) == 0) stop("factors needs at least one of ", toString(FACTORS$key), call. = FALSE)
  if (length(unknown) > 0) {
    stop("unknown factors: ", toString(unknown), "; possible: ", toString(FACTORS$key), call. = FALSE)
  }
  if (anyDuplicated(factors)) {
    stop("factors has ", toString(unique(factors[duplicated(factors)])), " twice", call. = FALSE)
  }
  factors
}

#' Write the settings that were used, changes included; read_settings(path = ) gives them back.
write_settings <- function(settings, path) {
  yaml::write_yaml(unclass(settings), path, handlers = list(logical = yaml::verbatim_logical))
}

#' c("level=0.9", "factors=[gdp, freedom]") -> list(level = 0.9, factors = c("gdp", "freedom")).
parse_changes <- function(items) {
  changes <- list()
  for (item in items) {
    key <- sub("=.*", "", item)
    if (!grepl("=", item, fixed = TRUE) || key == "") stop("expected KEY=VALUE, got ", item, call. = FALSE)
    value <- yaml::yaml.load(sub("^[^=]*=", "", item))
    if (is.null(value)) stop(key, " has no value", call. = FALSE)
    changes[[key]] <- value
  }
  changes
}

read_only <- function(x, name, value) stop("settings are read-only: use changes = list(...)", call. = FALSE)
`$<-.settings` <- read_only
`[[<-.settings` <- read_only
