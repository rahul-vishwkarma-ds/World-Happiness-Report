# make_figures.R
# ==============
# The figures of the README and the report, from the records of the main run. Start it in the project folder:
#
#     Rscript scripts/make_figures.R      # -> report/figures/{correlations,ranking,places,years}.png

pkgload::load_all(quiet = TRUE)

paths <- read_settings("paths")
experiment <- file.path(paths$experiments, "01_happiness")
main <- read_run(file.path(experiment, "r01_three_years"))$metrics
summary <- read_json(file.path(experiment, "data_summary.json"))

figure <- function(name) file.path(paths$figures, paste0(name, ".png"))
save_figure(plot_correlations(main), figure("correlations"), width = 8.5, height = 3.4)
save_figure(plot_ranking(main$ranking), figure("ranking"), width = 8.5, height = 5.2)
save_figure(plot_places(summary$compare), figure("places"), width = 8.5, height = 4)
save_figure(plot_years(summary$series, c("score", "gdp"), c("Germany", "Afghanistan", "India")), figure("years"),
            width = 8.5, height = 3.2)
cat("written to ", paths$figures, "\n", sep = "")
