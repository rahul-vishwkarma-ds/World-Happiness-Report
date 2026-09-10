library(dplyr)

#' Clean and Prepare Happiness Data
#' 
#' Loads the raw dataset, renames columns, subsets required features, 
#' and saves to the processed_data directory.
#'
#' @param raw_path Path to the raw CSV file
#' @param processed_path Path to save the processed CSV file
#' @return A cleaned data.frame
prep_happiness_data <- function(raw_path = "data/raw_data/Happiness.csv", 
                                processed_path = "data/processed_data/cleaned_happiness.csv") {
  
  if(!file.exists(raw_path)) {
    stop("Raw data file not found at: ", raw_path)
  }
  
  message("Loading raw data from: ", raw_path)
  data_set <- read.csv2(file = raw_path, header = TRUE)
  
  message("Cleaning columns...")
  names(data_set)[c(4,7,18)] <- c("Log.GDP", "Life.Freedom", "avg.gini")
  
  # Subset to necessary columns
  data_set <- data_set[, c("Country.name", "Year", "Life.Ladder", "Log.GDP", 
                           "Life.Freedom", "GINI.index..World.Bank.estimate.", "avg.gini")]
  
  message("Saving processed data to: ", processed_path)
  write.csv(data_set, file = processed_path, row.names = FALSE)
  
  return(data_set)
}
