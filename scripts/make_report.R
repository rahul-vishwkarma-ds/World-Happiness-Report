# make_report.R
# =============
# The two-page report, from the records of the runs. Start it in the project folder; the PDF needs pdflatex:
#
#     Rscript scripts/make_report.R    # -> report/01_happiness/01_happiness_report.{md,tex,pdf}
#
# The text is in R/report.R, the figures are made by scripts/make_figures.R.

pkgload::load_all(quiet = TRUE)

name <- "01_happiness"
blocks <- report_blocks(file.path(read_settings("paths")$experiments, name))
folder <- file.path("report", name)
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
write_text <- function(text, ending) writeLines(text, file.path(folder, paste0(REPORT_NAME, ".", ending)), sep = "", useBytes = TRUE)
write_text(as_markdown(blocks), "md")
write_text(as_latex(blocks), "tex")

if (Sys.which("pdflatex") == "") stop("pdflatex not found: .md and .tex are written, but no PDF")
setwd(folder)
output <- system2("pdflatex", c("-interaction=nonstopmode", "-halt-on-error", paste0(REPORT_NAME, ".tex")), stdout = TRUE)
if (!is.null(attr(output, "status"))) stop(paste(utils::tail(output, 30), collapse = "\n"))
unlink(paste0(REPORT_NAME, c(".aux", ".log")))
writeLines(grep("Overfull|Warning|Output written", output, value = TRUE))
