# experiments.R
# =============
# A plan (experiments/<plan>/hypothesis.yaml) lists runs, a run folder keeps everything about one analysis.
#
#     plan <- read_plan("experiments/01_happiness")
#     run_plan(plan)                                               # every run that is not finished yet
#     run <- read_run("experiments/01_happiness/r01_three_years")
#     run$metrics$correlations
#
# Files of a run folder:
#
#   analysis.yaml    the settings that were used
#   metrics.json     all results
#   correlations.png the correlation of every factor with the total score, with intervals
#   run_info.json    time, data file, git commit, versions; written last, so a run with this file is finished

PACKAGES <- c("ggplot2", "jsonlite", "yaml")
RUN_NAME <- "^[A-Za-z0-9_]+$"
RUN_LABEL <- "^r[0-9]{2}_[A-Za-z0-9_]+$"

#' statement and runs of a plan; the runs are complete settings.
read_plan <- function(folder) {
  file <- file.path(folder, "hypothesis.yaml")
  if (!file.exists(file)) stop("no plan found: ", file, call. = FALSE)
  raw <- yaml::read_yaml(file)
  unknown <- setdiff(names(raw), c("statement", "runs"))
  if (length(unknown) > 0) stop(file, ": unknown keys: ", toString(unknown), call. = FALSE)
  wrong <- names(raw$runs)[!grepl(RUN_LABEL, names(raw$runs))]
  if (length(wrong) > 0) stop(file, ": a run must be called like r01_name, not ", toString(wrong), call. = FALSE)
  list(folder = normalizePath(folder), statement = raw$statement,
       runs = lapply(raw$runs, function(changes) read_settings("analysis", as.list(changes))))
}

#' Describe the data and run everything that is not finished. Existing results are never overwritten: if they
#' were made with other settings or data, this stops.
run_plan <- function(plan, out = plan$folder, dry_run = FALSE) {
  folders <- file.path(out, names(plan$runs))
  finished <- is_finished(folders)
  for (i in which(finished)) check_run(folders[i], plan$runs[[i]])
  main <- plan$runs[[1]]                                            # the summary belongs to the first run
  summary_file <- file.path(out, "data_summary.json")
  if (file.exists(summary_file)) check_summary(summary_file, main)
  if (all(finished) && file.exists(summary_file)) {
    message("nothing to do: every run is finished")
    return(invisible(folders))
  }
  if (dry_run) {
    for (label in names(plan$runs)[!finished]) message("would run ", label)
    return(invisible(folders))
  }
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(summary_file)) {
    record <- list(settings = unclass(main), data = data_files())
    write_json(c(record, data_summary(load_data(), main)), summary_file)
  }
  for (i in which(!finished)) {
    metrics <- run_analysis(folders[i], plan$runs[[i]])
    message(names(plan$runs)[i], ": ", describe(metrics))
  }
  invisible(folders)
}

#' One analysis with all its records.
run_analysis <- function(folder, settings) {
  metrics <- analyze(load_data(), settings)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  write_settings(settings, file.path(folder, "analysis.yaml"))
  write_json(metrics, file.path(folder, "metrics.json"))
  save_figure(plot_correlations(metrics), file.path(folder, "correlations.png"), width = 8.5, height = 3.4)
  write_json(run_info(), file.path(folder, "run_info.json"))
  invisible(metrics)
}

#' The correlations in one line.
describe <- function(metrics) {
  paste0(metrics$countries, " countries; ",
         with(metrics$correlations, paste(factor, number(estimate), collapse = ", ")))
}

is_finished <- function(folder) file.exists(file.path(folder, "run_info.json"))

read_run <- function(folder) {
  if (!is_finished(folder)) stop("not a finished run: ", folder, call. = FALSE)
  list(settings = read_settings("analysis", path = file.path(folder, "analysis.yaml")),
       metrics = read_json(file.path(folder, "metrics.json")), info = read_json(file.path(folder, "run_info.json")))
}

#' Stop if a finished run has other settings than expected, or was made from other data files.
check_run <- function(folder, settings) {
  run <- read_run(folder)
  check_record(basename(folder), run$settings, run$info$data, settings)
}

#' The same for data_summary.json.
check_summary <- function(file, settings) {
  summary <- read_json(file)
  check_record(basename(file), summary$settings, summary$data, settings)
}

check_record <- function(name, used, data, settings) {
  for (key in names(settings)) {
    if (!identical(used[[key]], settings[[key]])) {
      stop(name, " was made with other settings: ", key, " is ", toString(used[[key]]), ", but the plan has ",
           toString(settings[[key]]), ". Use another folder (--out).", call. = FALSE)
    }
  }
  current <- data_files()
  for (file in names(current)) {
    if (!identical(data[[file]], current[[file]])) {
      stop(name, " was made with other data than ", file, ". Use another folder (--out).", call. = FALSE)
    }
  }
}

#' base/r<NN>_<name> with the next free number.
next_run_folder <- function(base, name) {
  if (!grepl(RUN_NAME, name)) {
    stop("the name \"", name, "\" of a run may only have letters, digits and _", call. = FALSE)
  }
  existing <- list.files(base, pattern = "^r[0-9]{2}_")
  number <- max(0, as.integer(substr(existing, 2, 3))) + 1
  file.path(base, sprintf("r%02d_%s", number, name))
}

run_info <- function() {
  installed <- lapply(stats::setNames(PACKAGES, PACKAGES), function(name) as.character(utils::packageVersion(name)))
  list(created = format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), data = data_files(), git = git_describe(),
       versions = c(list(R = as.character(getRversion())), installed))
}

#' Checksum of the data file; its name is relative to the project, so it is the same on every computer.
data_files <- function() {
  file <- read_settings("paths")$data
  name <- sub(paste0(project_root(), "/"), "", file, fixed = TRUE)
  stats::setNames(as.list(unname(tools::md5sum(file))), name)
}

#' Commit of the code, with '-dirty' if R/, scripts/ or configs/ have changes that are not committed.
git_describe <- function() {
  git <- function(...) {
    suppressWarnings(system2("git", c("-C", shQuote(project_root()), ...), stdout = TRUE, stderr = FALSE))
  }
  commit <- tryCatch(git("rev-parse", "--short", "HEAD"), error = function(e) character())
  if (length(commit) != 1) return("unknown")
  paste0(commit, if (length(git("status", "--porcelain", "--", "R", "scripts", "configs")) > 0) "-dirty")
}

read_json <- function(path) jsonlite::read_json(path, simplifyVector = TRUE)

#' Numbers with all digits; NA and NULL as null.
write_json <- function(value, path) {
  jsonlite::write_json(value, path, auto_unbox = TRUE, digits = NA, pretty = TRUE, null = "null", na = "null")
}

#' Arguments of a script: c("plan", "--out", "x") -> list(positional = "plan", out = "x").
#' An option can be repeated. Unknown options stop.
read_arguments <- function(args, values = character(), flags = character()) {
  result <- list(positional = character())
  while (length(args) > 0) {
    name <- sub("^--", "", args[1])
    if (!startsWith(args[1], "--")) {
      result$positional <- c(result$positional, args[1])
    } else if (name %in% flags) {
      result[[name]] <- TRUE
    } else if (name %in% values) {
      if (length(args) < 2 || startsWith(args[2], "--")) stop("--", name, " needs a value", call. = FALSE)
      result[[name]] <- c(result[[name]], args[2])
      args <- args[-1]
    } else {
      stop("unknown option ", args[1], "; possible: ", toString(paste0("--", c(values, flags))), call. = FALSE)
    }
    args <- args[-1]
  }
  result
}
