# plotting.R
# ==========
# All figures. The functions ..._rows() give the numbers, the functions plot_... draw them.
#
#     plot_correlations(metrics)                                      # the eight factors with their intervals
#     plot_ranking(metrics$ranking)                                   # ten highest, Germany, ten lowest
#     plot_places(summary$compare)                                    # Germany, China and Hong Kong in every factor
#     plot_years(summary$series, c("score", "gdp"), c("Germany", "India"))

BLUE <- "#257de0"
ORANGE <- "#f47230"
GREEN <- "#0f8f6f"
INK <- "#191919"
GRAY <- "#666666"
GRID <- "#e4e4e4"
# A figure has at most three countries. Orange and green are hard to tell apart for some people, so the countries also
# have different shapes, or their names at the lines.
COUNTRY_COLORS <- c(Germany = BLUE, China = ORANGE, "Hong Kong" = GREEN, India = ORANGE, Afghanistan = GREEN)
COUNTRY_SHAPES <- c(Germany = 16, China = 17, "Hong Kong" = 15, India = 17, Afghanistan = 15)

#' One row per factor, highest correlation first. clear: zero is not in the interval.
correlation_rows <- function(metrics) {
  rows <- metrics$correlations
  data.frame(rows, text = interval(rows), clear = rows$low > 0 | rows$high < 0)
}

#' The first and the last `each` countries, and one country between them. text: the score, with its year if it is older.
ranking_rows <- function(ranking, middle = "Germany", each = 10) {
  highest <- utils::head(ranking, each)
  lowest <- utils::tail(ranking, each)
  between <- ranking[ranking$country == middle & !ranking$country %in% c(highest$country, lowest$country), ]
  rows <- rbind(highest, between, lowest)
  older <- rows$year < max(ranking$year)
  rows$text <- paste0(number(rows$score), ifelse(older, paste0(" (", rows$year, ")"), ""))
  rows$group <- rep(c("Highest", middle, "Lowest"), c(nrow(highest), nrow(between), nrow(lowest)))
  rownames(rows) <- NULL
  rows
}

#' The place of every country in every factor. The levels of label go from the bottom of the figure to its top.
place_rows <- function(compare) {
  compare$label <- factor(compare$label, levels = rev(unique(compare$label)))
  compare$text <- ifelse(is.na(compare$below), paste0(compare$country, ": no data"), "")
  compare
}

#' One row per country, year and measure.
year_rows <- function(series, measures, countries) {
  labels <- ifelse(measures == "score", "Total score", label_of(measures))
  rows <- do.call(rbind, lapply(seq_along(measures), function(i) {
    data.frame(series[c("country", "year")], measure = labels[i], value = series[[measures[i]]])
  }))
  rows <- rows[rows$country %in% countries & !is.na(rows$value), ]
  rows$measure <- factor(rows$measure, levels = labels)
  rows
}

theme_report <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      text = ggplot2::element_text(color = INK), axis.text = ggplot2::element_text(color = GRAY),
      axis.title = ggplot2::element_text(color = GRAY, size = 10),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(color = GRID, linewidth = 0.3),
      plot.background = ggplot2::element_rect(fill = "white", color = NA), legend.title = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(color = INK, hjust = 0, size = 11), plot.margin = ggplot2::margin(6, 10, 6, 6)
    )
}

#' Correlations with their intervals, one row each; blue if zero is not in the interval.
plot_correlations <- function(metrics) {
  rows <- correlation_rows(metrics)
  rows$label <- factor(rows$label, levels = rev(rows$label))
  ggplot2::ggplot(rows, ggplot2::aes(x = .data$estimate, y = .data$label, color = .data$clear)) +
    ggplot2::geom_vline(xintercept = 0, color = GRAY, linewidth = 0.5, linetype = "dashed") +
    ggplot2::geom_segment(ggplot2::aes(x = .data$low, xend = .data$high, yend = .data$label), linewidth = 0.9) +
    ggplot2::geom_point(size = 3) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), x = 1.06, color = INK, hjust = 0, size = 3.4) +
    ggplot2::scale_color_manual(values = c("TRUE" = BLUE, "FALSE" = GRAY), guide = "none") +
    ggplot2::scale_x_continuous(breaks = seq(-1, 1, 0.5), labels = number(seq(-1, 1, 0.5), 1)) +
    ggplot2::coord_cartesian(xlim = c(-1, 1), clip = "off") +
    ggplot2::labs(x = "Correlation with the total score (0 = no linear relation)", y = NULL) +
    theme_report() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), plot.margin = ggplot2::margin(6, 135, 6, 6),
                   axis.text.y = ggplot2::element_text(color = INK, size = 10))
}

#' The highest and lowest scores as points, Germany in another color between them.
plot_ranking <- function(ranking, middle = "Germany") {
  rows <- ranking_rows(ranking, middle)
  rows$name <- factor(paste0(rows$rank, ". ", rows$country), levels = rev(paste0(rows$rank, ". ", rows$country)))
  rows$group <- factor(rows$group, levels = unique(rows$group))
  ggplot2::ggplot(rows, ggplot2::aes(x = .data$score, y = .data$name)) +
    ggplot2::geom_point(ggplot2::aes(color = .data$country == middle), size = 3) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), color = INK, hjust = 0, nudge_x = 0.12, size = 3.3) +
    ggplot2::facet_grid(group ~ ., scales = "free_y", space = "free_y") +
    ggplot2::scale_color_manual(values = c("TRUE" = ORANGE, "FALSE" = BLUE), guide = "none") +
    ggplot2::scale_x_continuous(breaks = 0:10) +
    ggplot2::coord_cartesian(xlim = c(2, 9)) +
    ggplot2::labs(x = "Total score (0 = worst possible life, 10 = best possible life)", y = NULL) +
    theme_report() +
    ggplot2::theme(strip.text.y = ggplot2::element_blank(), panel.spacing = grid::unit(10, "pt"),
                   axis.text.y = ggplot2::element_text(color = INK, size = 9.5))
}

#' The place of a few countries among all countries, from 0 (lowest value) to 100 (highest value), for every factor.
plot_places <- function(compare) {
  rows <- place_rows(compare)
  countries <- unique(rows$country)
  shown <- rows[!is.na(rows$below), ]
  ggplot2::ggplot(shown, ggplot2::aes(x = .data$below, y = .data$label)) +
    ggplot2::geom_line(ggplot2::aes(group = .data$label), color = GRID, linewidth = 1.6) +
    ggplot2::geom_point(ggplot2::aes(color = .data$country, shape = .data$country), size = 3.4) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), data = rows[is.na(rows$below), ], x = 50, color = GRAY,
                       size = 3.4) +
    ggplot2::scale_color_manual(values = COUNTRY_COLORS[countries], breaks = countries) +
    ggplot2::scale_shape_manual(values = COUNTRY_SHAPES[countries], breaks = countries) +
    ggplot2::scale_y_discrete(limits = levels(rows$label)) +
    ggplot2::scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25)) +
    ggplot2::labs(x = "Percent of the other countries that have a lower value", y = NULL) +
    theme_report() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), legend.position = "top",
                   legend.text = ggplot2::element_text(size = 10.5),
                   axis.text.y = ggplot2::element_text(color = INK, size = 10))
}

#' Lines over the years, one panel per measure, with the names of the countries at the right end.
plot_years <- function(series, measures, countries) {
  rows <- year_rows(series, measures, countries)
  ends <- do.call(rbind, lapply(split(rows, list(rows$measure, rows$country), drop = TRUE), function(line) {
    line[which.max(line$year), ]
  }))
  ends <- do.call(rbind, lapply(split(ends, ends$measure), function(panel) {
    values <- rows$value[rows$measure == panel$measure[1]]
    panel$at <- spread_out(panel$value, diff(range(values)) * 0.07)
    panel
  }))
  ggplot2::ggplot(rows, ggplot2::aes(x = .data$year, y = .data$value, color = .data$country)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 1.6) +
    ggplot2::geom_text(ggplot2::aes(y = .data$at, label = .data$country), data = ends, x = max(rows$year) + 0.5,
                       color = INK, hjust = 0, size = 3.4) +
    ggplot2::facet_wrap(ggplot2::vars(.data$measure), scales = "free_y") +
    ggplot2::scale_color_manual(values = COUNTRY_COLORS[countries], guide = "none") +
    ggplot2::scale_x_continuous(breaks = seq(2006, 2018, 4)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    theme_report() +
    ggplot2::theme(panel.spacing = grid::unit(75, "pt"), plot.margin = ggplot2::margin(6, 75, 6, 6))
}

#' Move values that are closer to each other than `gap`, so that their labels do not cover each other.
spread_out <- function(values, gap) {
  order <- order(values)
  sorted <- values[order]
  for (i in seq_along(sorted)[-1]) sorted[i] <- max(sorted[i], sorted[i - 1] + gap)
  sorted <- sorted - mean(sorted - values[order])
  sorted[order(order)]
}

save_figure <- function(figure, path, width, height) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, figure, width = width, height = height, dpi = 160, bg = "white")
  invisible(path)
}
