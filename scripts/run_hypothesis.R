# run_hypothesis.R
# ================
# Describes the data and makes every run of a plan (experiments/<plan>/hypothesis.yaml). Finished runs are skipped;
# results made with other settings or data stop it. Start it in the project folder:
#
#     Rscript scripts/run_hypothesis.R experiments/01_happiness --dry-run        # only show what is missing
#     Rscript scripts/run_hypothesis.R experiments/01_happiness --out repeat     # everything again, elsewhere

pkgload::load_all(quiet = TRUE)

args <- read_arguments(commandArgs(trailingOnly = TRUE), values = "out", flags = "dry-run")
if (length(args$positional) != 1) {
  stop("usage: Rscript scripts/run_hypothesis.R experiments/<plan> [--out FOLDER] [--dry-run]")
}
plan <- read_plan(args$positional)
run_plan(plan, out = if (is.null(args$out)) plan$folder else args$out, dry_run = isTRUE(args[["dry-run"]]))
