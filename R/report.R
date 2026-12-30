# report.R
# ========
# The two-page report on experiment 01. Every number comes from the records of the runs. The text is written here:
# read it again when the numbers change.
#
#     blocks <- report_blocks("experiments/01_happiness")        # the content: a list of blocks
#     as_markdown(blocks); as_latex(blocks)                      # the same content in two formats

REPORT_NAME <- "01_happiness_report"

# ---------------------------------------------------------------- the content

report_blocks <- function(experiment) {
  summary <- read_json(file.path(experiment, "data_summary.json"))
  labels <- c(main = "r01_three_years", all = "r02_all_countries", report = "r03_report")
  runs <- lapply(labels, function(label) read_run(file.path(experiment, label)))
  metrics <- lapply(runs, `[[`, "metrics")
  list(
    block_title("What Do Happy Countries Have in Common?",
                c("Rahul Vishwkarma \u00b7 30 December 2026",
                  "Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund")),
    block_head("Question"), block_text(question()),
    block_head("Setup"), block_pair(setup_data(summary, metrics$main), setup_analysis(runs$main)),
    block_head("Results"), factors_table(metrics$main, summary),
    block_figure("correlations", paste("Correlation of every factor with the total score, with 95 % intervals.",
                                       "Blue: zero is not in the interval."), 0.8),
    block_head("Findings"), block_findings(main_findings(metrics, summary)),
    block_page(),
    block_title("Three Countries, Fourteen Years and the First Report",
                "Germany, China and Hong Kong; richer and happier over time; what was corrected; what the data cannot say"),
    block_head("Germany, China and Hong Kong"), block_text(three_countries(summary)),
    block_figure("places", "Place among all countries. For corruption and negative feelings, a low place is good.", 0.56),
    block_head("Does a country get happier when it gets richer?"), block_text(over_the_years(summary)),
    block_figure("years", "Total score and GDP per person (logarithm) over the years.", 0.62),
    block_head("Unequal incomes and missing values"), block_findings(gini_and_missing(metrics$main, summary)),
    block_head("What changed since the first report"), block_findings(changes(metrics, summary)),
    block_head("Limits"), block_text(limits()),
    block_head("Sources"), block_text(sources())
  )
}

question <- function() {
  paste("\"Paul\" wants to leave Germany. Where are people most satisfied with their lives, and what do these countries have in",
        "common? The data are those of the World Happiness Report 2019. **Statement of the plan:** in happier countries, people",
        "are richer, live longer in good health, have more support and more freedom. All results were known before this version",
        "was planned: it is a corrected analysis of the course project of 2024. It describes countries and does not show causes.")
}

setup_data <- function(summary, main) {
  years <- table(main$ranking$year)
  list(title = "Data", rows = list(
    c("Rows", paste0(format(summary$rows, big.mark = ","), ": ", summary$countries, " countries, ", summary$years[1], " to ",
                     summary$years[2])),
    c("Total score", "average answer, 0 (worst possible life) to 10 (best possible life)"),
    c("Factors", "eight, see the table below"),
    c("Countries", paste0(main$countries, " with a score from 2015 or later; ", years[["2018"]], " of them from 2018"))
  ))
}

setup_analysis <- function(run) {
  list(title = "Analysis", rows = list(
    c("Values", paste("latest value of every country and factor, at most", run$settings$max_age, "years older than 2018")),
    c("Main result", "correlation of every factor with the total score (Pearson)"),
    c("Checks", "correlation by ranks; all countries, any year; the report's selection"),
    c("Software", paste("R", run$info$versions$R))
  ))
}

short_label <- function(factor) sub(" (logarithm)", "", label_of(factor), fixed = TRUE)

#' One row per factor: averages of the ten highest countries, Germany, averages of the ten lowest, correlation.
factors_table <- function(main, summary) {
  germany <- summary$compare[summary$compare$country == "Germany", ]
  rows <- lapply(seq_len(nrow(main$correlations)), function(i) {
    key <- main$correlations$factor[i]
    ends <- main$ends[main$ends$factor == key, ]
    c(short_label(key), with_unit(c(ends$highest, germany$value[germany$measure == key], ends$lowest), key),
      interval(main$correlations[i, ]))
  })
  used <- range(main$correlations$countries)
  note <- paste0("Averages of the ten countries with the highest and the ten with the lowest scores; countries without a value are left ",
                 "out. The GDP is averaged on the logarithmic scale, so that one very rich country does not count too much. Generosity: ",
                 "above 0 means more than expected for a country with this GDP. Each correlation uses ", used[1], " to ", used[2],
                 " countries.")
  block_table(c("Factor", "Ten highest", "Germany", "Ten lowest", "Correlation with the score"), rows, note = note)
}

#' "Finland (7.86)", with the year if it is not the last one.
with_score <- function(ranking, countries) {
  rows <- ranking[match(countries, ranking$country), ]
  paste0(rows$country, " (", number(rows$score), ifelse(rows$year < 2018, paste0(", ", rows$year), ""), ")")
}

and_list <- function(items) paste(paste(utils::head(items, -1), collapse = ", "), "and", utils::tail(items, 1))

main_findings <- function(metrics, summary) {
  main <- metrics$main
  ranking <- main$ranking
  r <- function(key) number(main$correlations$estimate[main$correlations$factor == key])
  ranks <- main$correlations$by_ranks[main$correlations$factor == "corruption"]
  health <- main$between$estimate[main$between$first == "gdp" & main$between$second == "health"]
  rows <- match(main$correlations$factor, metrics$all$correlations$factor)
  change <- max(abs(main$correlations$estimate - metrics$all$correlations$estimate[rows]))
  germany <- ranking[ranking$country == "Germany", ]
  list(
    c("Most and least satisfied.",
      paste0("Highest: ", and_list(with_score(ranking, ranking$country[1:3])), ". Lowest: ",
             and_list(with_score(ranking, rev(ranking$country)[1:3])), ". Germany is number ", germany$rank, " of ",
             main$countries, " with ", number(germany$score), ".")),
    c("In happier countries, people are richer, live longer in good health and have more support.",
      paste0("These three correlations are the strongest (", r("gdp"), ", ", r("health"), " and ", r("support"),
             "). Freedom (", r("freedom"), ") and positive feelings (", r("positive"), ") follow.")),
    c("Two factors need care.",
      paste0("Generosity shows no relation, but the authors already took the influence of the GDP out of it. Corruption has ",
             r("corruption"), ", but only ", number(ranks), " by ranks: a few countries with little corruption make the ",
             "difference.")),
    c("The factors belong together.",
      paste0("GDP and healthy life expectancy have a correlation of ", number(health), " with each other. So the data do not ",
             "say which factor matters, and they do not show causes.")),
    c("The choice of the countries does not matter much.",
      paste0("With the latest values of any year, all ", metrics$all$countries, " countries are in, and no correlation changes ",
             "by more than ", number(ceiling(100 * change) / 100), "."))
  )
}

three_countries <- function(summary) {
  value <- function(country, measure) {
    summary$compare$value[summary$compare$country == country & summary$compare$measure == measure]
  }
  freedom <- vapply(c("China", "Germany", "Hong Kong"), value, 0, measure = "freedom")
  germany <- range(summary$series$freedom[summary$series$country == "Germany"], na.rm = TRUE)
  paste0("Germany has the highest score of the three (", number(value("Germany", "score")), "), before Hong Kong (",
         number(value("Hong Kong", "score")), ", 2017) and China (", number(value("China", "score")), "). Hong Kong is richer than ",
         "Germany, and people live longer in good health there. In freedom to make life choices, China has the highest latest value (",
         with_unit(freedom[[1]], "freedom"), "; Germany ", with_unit(freedom[[2]], "freedom"), ", Hong Kong ",
         with_unit(freedom[[3]], "freedom"), "). But this value changes a lot: in Germany, it was between ",
         with_unit(germany[1], "freedom"), " and ", with_unit(germany[2], "freedom"), " since 2005.")
}

#' Score of a country in one year.
score_in <- function(summary, country, year) {
  number(summary$series$score[summary$series$country == country & summary$series$year == year])
}

over_the_years <- function(summary) {
  within <- summary$within
  india <- within$by_country$correlation[within$by_country$country == "India"]
  paste0("Not always. India got much richer, but its score fell from ", score_in(summary, "India", 2006), " (2006) to ",
         score_in(summary, "India", 2018), " (2018); the correlation over the years is ", number(india), ". In ", within$negative,
         " of ", within$countries, " countries with at least ", ENOUGH_YEARS, " years of data, this correlation is negative; India ",
         "has the lowest. So \"richer is happier\" is true between countries, but not for every country over time.")
}

gini_and_missing <- function(main, summary) {
  gini <- summary$gini
  ends <- function(rows) paste0(rows$country[1], " (", number(rows$gini[1], 3), ")")
  list(
    c("Countries with more equal incomes have higher scores:",
      paste0("correlation ", interval(gini$correlation), " with the Gini index, ", gini$correlation$countries, " countries. The index ",
             "goes from ", ends(gini$lowest), " to ", ends(gini$highest), "; Germany has ", number(gini$germany, 3),
             ". It is the World Bank's average of 2000 to 2016, because there is no value for 2018. An index from incomes named in ",
             "the survey gives ", number(gini$survey$correlation$estimate), ".")),
    c("Values are not missing by chance.",
      paste0(length(main$missing$corruption), " of ", main$countries, " countries have no recent value for corruption, among them ",
             "China: in several countries, these questions were not asked. A missing value is replaced only by an older value of the ",
             "same country, which is typically closer to the truth than the average of the others (notebook)."))
  )
}

changes <- function(metrics, summary) {
  report <- metrics$report$correlations
  list(
    c("Wrong figures.", paste("\"Life.Ladder and Log.GDP of India\" showed ants on sandwiches, from the next course project; the curve",
                              "of Finland and Germany was called \"India\".")),
    c("Missing parts.", paste("Only two of the eight factors were analysed, GDP and freedom. The text allowed values that are up to",
                              "three years old, but the code took any year.")),
    c("Statements without support.",
      paste("China was called \"far behind\" in freedom, GDP and freedom were read as the quality of Asian food and as causes",
            "of the score, and shares of countries as shares of the world's population.")),
    c("Wrong formula.", "The printed formula was not that of the Gini index of incomes. The values were right."),
    c("The report's correlations are reproduced:",
      paste0(number(report$estimate[1], 3), " (GDP) and ", number(report$estimate[2], 3), " (freedom), ", metrics$report$countries,
             " countries."))
  )
}

limits <- function() {
  paste("Averages of countries, not of people: India counts as much as Malta. About 1,000 people per country and year, so small",
        "differences can be chance. The GDP of 2018 is a forecast, and the healthy life expectancy after 2016 is extrapolated.",
        "The data end in 2018.")
}

sources <- function() {
  paste("J. F. Helliwell, H. Huang, S. Wang (2019), Statistical Appendix 1 for Chapter 2 of World Happiness Report 2019 (data and",
        "definitions). Task and data file: Case Studies I, TU Dortmund, summer 2024.")
}

# ---------------------------------------------------------------- blocks

block <- function(type, ...) structure(list(...), class = type)
block_title <- function(title, subtitle) block("title", title = title, subtitle = subtitle)
block_head <- function(text) block("head", text = text)
block_text <- function(text) block("text", text = text)
block_pair <- function(left, right) block("pair", parts = list(left, right))              # two lists of (name, text)
block_table <- function(header, rows, note = NULL) block("table", header = header, rows = rows, note = note)
block_findings <- function(pairs) block("findings", pairs = pairs)                        # (sentence in bold, text)
block_figure <- function(name, caption, width) block("figure", name = name, caption = caption, width = width)
block_page <- function() block("page")

# ---------------------------------------------------------------- Markdown

as_markdown <- function(blocks) {
  texts <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = c(paste("#", b$title), b$subtitle),
      head = paste("##", b$text),
      text = b$text,
      pair = vapply(b$parts, function(part) md_table(c(part$title, ""), part$rows, "---"), ""),
      table = c(md_table(b$header, b$rows, "---:"), b$note),
      findings = vapply(b$pairs, function(pair) paste0("**", pair[1], "** ", pair[2]), ""),
      figure = c(sprintf("![%s](../figures/%s.png)", b$caption, b$name), b$caption),
      page = NULL
    )
  }))
  paste0(paste(texts, collapse = "\n\n"), "\n")
}

md_table <- function(header, rows, others) {
  lines <- c(list(header, c("---", rep(others, length(header) - 1))), rows)
  paste(vapply(lines, function(line) paste0("| ", paste(line, collapse = " | "), " |"), ""), collapse = "\n")
}

# ---------------------------------------------------------------- LaTeX

PREAMBLE <- r"(\documentclass[10pt,a4paper]{article}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage{lmodern,microtype}
\usepackage[margin=1.4cm,top=1.1cm,bottom=1.0cm]{geometry}
\usepackage{xcolor}
\usepackage{amsmath,booktabs,graphicx,tabularx}
\definecolor{accent}{HTML}{1F3A7A}   % headings
\pagestyle{empty}
\setlength{\parindent}{0pt}
\newcolumntype{L}{>{\raggedright\arraybackslash}X}
\renewcommand{\arraystretch}{1.1}
\newcommand{\head}[1]{\vspace{5pt}{\large\bfseries\color{accent} #1}\par\vspace{-3pt}{\color{accent}\rule{\linewidth}{0.6pt}}\par\vspace{2pt}})"

#' Plain text with **bold** -> LaTeX
to_tex <- function(text) {
  text <- gsub("&", "\\&", text, fixed = TRUE)
  text <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", text, perl = TRUE)
  text <- gsub("\"(.+?)\"", "``\\1''", text, perl = TRUE)
  text <- gsub(" %", "\\,\\%", text, fixed = TRUE)
  signs <- c("\u00b7" = "\\textperiodcentered{}", "\u00d7" = "$\\times$", "\u2212" = "$-$", "\u2013" = "--")
  for (sign in names(signs)) text <- gsub(sign, signs[[sign]], text, fixed = TRUE)
  gsub(" = ", "~=~", text, fixed = TRUE)
}

as_latex <- function(blocks) {
  body <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = paste0("{\\LARGE\\bfseries\\color{accent} ", to_tex(b$title), "}\\par\\vspace{2pt}\n{\\small ", paste(to_tex(b$subtitle), collapse = "\\\\\n"), "}\\par"),
      head = paste0("\\head{", to_tex(b$text), "}"),
      text = paste0("{\\small ", to_tex(b$text), "\\par}"),
      pair = paste0("{\\footnotesize\n", tex_setup(b$parts[[1]]), "\\hfill\n", tex_setup(b$parts[[2]]), "\\par}"),
      table = paste0("\\vspace{3pt}{\\footnotesize\\setlength{\\tabcolsep}{4.5pt}\n", tex_table(b$header, b$rows), "\\par",
                     if (!is.null(b$note)) paste0("\\vspace{2pt}\n", to_tex(b$note), "\\par"), "}"),
      findings = paste(vapply(b$pairs, function(pair) {
        paste0("{\\small\\textbf{\\color{accent}", to_tex(pair[1]), "} ", to_tex(pair[2]), "\\par}\\vspace{2pt}")
      }, ""), collapse = "\n"),
      figure = paste0("\\begin{center}\\includegraphics[width=", b$width, "\\linewidth]{../figures/", b$name,
                      ".png}\\\\[-1pt]{\\footnotesize ", to_tex(b$caption), "}\\end{center}"),
      page = "\\newpage"
    )
  }))
  paste0("% Source of ", REPORT_NAME, ".pdf, made by scripts/make_report.R: change the text in R/report.R.\n", PREAMBLE,
         "\n\n\\begin{document}\n\n", paste(body, collapse = "\n\n"), "\n\n\\end{document}\n")
}

tex_row <- function(cells) paste(paste(vapply(cells, to_tex, ""), collapse = " & "), "\\\\")

tex_setup <- function(part) {
  paste0("\\begin{minipage}[t]{0.485\\linewidth}\n\\begin{tabularx}{\\linewidth}[t]{@{}lL@{}}\n",
         "\\multicolumn{2}{@{}l}{\\textbf{\\color{accent}", to_tex(part$title), "}} \\\\\n\\midrule\n",
         paste(vapply(part$rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabularx}\n\\end{minipage}")
}

tex_table <- function(header, rows) {
  names <- paste(sprintf("\\textbf{\\color{accent}%s}", vapply(header, to_tex, "")), collapse = " & ")
  paste0("\\begin{tabular}[t]{@{}l", strrep("r", length(header) - 1), "@{}}\n", names, " \\\\\n\\midrule\n",
         paste(vapply(rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabular}")
}
