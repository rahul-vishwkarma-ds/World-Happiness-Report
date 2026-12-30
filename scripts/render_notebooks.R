# render_notebooks.R
# ==================
# Runs both notebooks from top to bottom and writes the pages that GitHub shows. Start it in the project folder:
#
#     Rscript scripts/render_notebooks.R        # notebooks/*.Rmd -> notebooks/*.md and notebooks/figures/

knitr::opts_knit$set(progress = FALSE, verbose = FALSE)
knitr::opts_chunk$set(error = FALSE)   # stop at the first error
notebooks <- normalizePath(Sys.glob("notebooks/*.Rmd"))
setwd("notebooks")
for (notebook in notebooks) {
  knitr::knit(notebook, sub("\\.Rmd$", ".md", notebook), envir = new.env(), quiet = TRUE)
  cat("written:", sub("\\.Rmd$", ".md", basename(notebook)), "\n")
}
