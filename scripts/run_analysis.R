# ==============================================================================
# World Happiness Report - Main Execution Script
# ==============================================================================

# 1. Load helper functions
source("R/data_prep.R")
source("R/plotting_helpers.R")

# Suppress default Rplots.pdf generation
pdf(NULL)

# 2. Prepare Data
# This will load the raw data, clean it, and save it to data/processed_data/
data_set <- prep_happiness_data(raw_path = "data/raw_data/Happiness.csv", 
                                processed_path = "data/processed_data/cleaned_happiness.csv")

# Ensure output directory for figures exists
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

# 3. Generate Analysis & Visualizations

# --- Country Comparisons ---
plot_life_ladder_comparison(data_set, "Finland", "Afghanistan", 
                            title = "Life Ladder: Finland vs Afghanistan",
                            out_path = "output/figures/ladder_finland_afghanistan.png")

plot_life_ladder_comparison(data_set, "Finland", "Germany", 
                            title = "Life Ladder: Finland vs Germany",
                            out_path = "output/figures/ladder_finland_germany.png")

plot_life_ladder_comparison(data_set, "Germany", "Afghanistan", 
                            title = "Life Ladder: Germany vs Afghanistan",
                            out_path = "output/figures/ladder_germany_afghanistan.png")

plot_log_gdp_comparison(data_set, "Germany", "Afghanistan", 
                        title = "Log GDP: Germany vs Afghanistan",
                        out_path = "output/figures/gdp_germany_afghanistan.png")

# --- Global Metrics ---
plot_correlation_matrix(data_set, out_path = "output/figures/correlation_matrix.png")
plot_gini_boxplot(data_set, out_path = "output/figures/gini_boxplot.png")

# --- Specific Feature Comparisons (Germany, HK, China) ---
compare_countries <- c("Germany", "Hong Kong S.A.R. of China", "China")
plot_feature_boxplot(data_set, compare_countries, "Life.Freedom", 
                     title = "Life Freedom by Country",
                     out_path = "output/figures/freedom_boxplot.png")

plot_feature_boxplot(data_set, compare_countries, "Log.GDP", 
                     title = "Log GDP by Country",
                     out_path = "output/figures/gdp_boxplot.png")

message("Execution complete! All processed data and figures have been saved.")
