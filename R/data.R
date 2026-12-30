# data.R
# ======
# From the course file to one row per country, with the latest value of every factor.

#' The eight factors that the assignment names: short name, column of the file, label.
FACTORS <- data.frame(
  key = c("gdp", "support", "health", "freedom", "generosity", "corruption", "positive", "negative"),
  column = c("Log.GDP.per.capita", "Social.support", "Healthy.life.expectancy.at.birth",
             "Freedom.to.make.life.choices", "Generosity", "Perceptions.of.corruption", "Positive.affect",
             "Negative.affect"),
  label = c("GDP per person (logarithm)", "Social support", "Healthy life expectancy",
            "Freedom to make life choices", "Generosity", "Perceived corruption", "Positive feelings",
            "Negative feelings")
)
