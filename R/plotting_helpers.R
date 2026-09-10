library(ggplot2)
library(dplyr)
library(corrplot)

plot_life_ladder_comparison <- function(data_set, country1, country2, title, out_path = NULL) {
  c1_data <- data_set %>% filter(Country.name == country1)
  c2_data <- data_set %>% filter(Country.name == country2)
  
  p <- ggplot() +
    geom_line(data = c1_data, aes(x = Year, y = Life.Ladder, col = country1)) +
    geom_line(data = c2_data, aes(x = Year, y = Life.Ladder, col = country2)) +
    labs(title = title, x = "Year", y = "Life Ladder Score", color = "Country") +
    theme_minimal() + 
    theme(legend.position = c(0.8, 0.5))
  
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}

plot_log_gdp_comparison <- function(data_set, country1, country2, title, out_path = NULL) {
  c1_data <- data_set %>% filter(Country.name == country1)
  c2_data <- data_set %>% filter(Country.name == country2)
  
  p <- ggplot() +
    geom_line(data = c1_data, aes(x = Year, y = Log.GDP, col = country1)) +
    geom_line(data = c2_data, aes(x = Year, y = Log.GDP, col = country2)) +
    labs(title = title, x = "Year", y = "Log GDP", color = "Country") +
    theme_minimal() + 
    theme(legend.position = c(0.8, 0.5))
  
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}

plot_correlation_matrix <- function(data_set, out_path = NULL) {
  data_last_year <- data_set %>% group_by(Country.name) %>% filter(Year == max(Year))
  data_last_ladder <- data_last_year[, c("Life.Ladder", "Log.GDP", "Life.Freedom")]
  
  data_last_corr <- na.omit(data_last_ladder)
  corr_matrix <- cor(data_last_corr)
  
  if(!is.null(out_path)) {
    png(out_path, width = 600, height = 600)
    corrplot.mixed(corr = corr_matrix, order = 'AOE', main = "Correlation Plot", mar = c(1, 1, 3, 2), tl.cex = 0.8)
    dev.off()
  } else {
    corrplot.mixed(corr = corr_matrix, order = 'AOE', main = "Correlation Plot", mar = c(1, 1, 3, 2), tl.cex = 0.8)
  }
}

plot_gini_boxplot <- function(data_set, out_path = NULL) {
  data_avg_gini <- na.omit(data_set[, c("Country.name", "Year", "avg.gini")]) %>%
    group_by(Country.name) %>% filter(Year == max(Year))
  
  p <- ggplot(data_avg_gini, aes(x = "", y = avg.gini)) +
    geom_boxplot(fill = "lightblue", color = "blue") +
    labs(title = "Average Gini index of Income over 2000-16", y = "GINI Index", x = "") +
    theme_minimal()
    
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}

plot_feature_boxplot <- function(data_set, countries, feature, title, out_path = NULL) {
  filtered_data <- na.omit(data_set %>% filter(Country.name %in% countries))
  
  p <- ggplot(filtered_data, aes_string(x = "Country.name", y = feature, fill = "Country.name")) +
    geom_boxplot() +
    labs(title = title, x = "Country", y = feature) +
    theme_minimal() + 
    theme(legend.position = "none")
    
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}
