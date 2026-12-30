# format.R
# ========
# Numbers as text, the same in figures, notebooks, README and report.
#
#     number(0.7643)                                    # "0.76"
#     interval(metrics$correlations[1, ])               # "0.76 (0.69 to 0.82)"

#' Fixed number of decimals, with a real minus sign. signif() removes the noise of the last digits.
number <- function(x, digits = 2) {
  x <- round(signif(x, 12), digits)
  gsub("-", "\u2212", formatC(ifelse(x == 0, 0, x), format = "f", digits = digits), fixed = TRUE)
}

interval <- function(rows, digits = 2) {
  paste0(number(rows$estimate, digits), " (", number(rows$low, digits), " to ",
         number(rows$high, digits), ")")
}

#' Values of one factor in units that are easy to read: the GDP as money, healthy life in years, shares in percent.
with_unit <- function(x, factor) {
  text <- switch(factor,
    gdp = paste(formatC(round(exp(x), -2), format = "d", big.mark = ","), "dollars"),
    health = paste(number(x, 0), "years"),
    generosity = number(x),
    paste(number(100 * x, 0), "%"))
  ifelse(is.na(x), "no data", text)
}
