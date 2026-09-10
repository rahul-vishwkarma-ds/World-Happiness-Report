# World Happiness Report Dataset

## Source

Raw dataset: `data/raw_data/Happiness.csv`

## Description

This dataset contains socioeconomic and happiness metrics for various countries over time.

## Key Variables Used

- **Country.name**: The name of the country.
- **Year**: The year of the data record.
- **Life.Ladder**: The Cantril Ladder score, a measure of subjective well-being (happiness).
- **Log.GDP** (originally `Log.GDP.per.capita`): The natural logarithm of the country's GDP per capita.
- **Life.Freedom** (originally `Freedom.to.make.life.choices`): The national average of binary responses to the GWP question about freedom.
- **avg.gini** (originally `gini.of.household.income.reported.in.Gallup..by.wp5.year`): The GINI index of household income inequality.

## Data Processing

The raw data is processed by `R/data_prep.R`. The processing includes: 1. Loading the raw `.csv2` file. 2. Renaming verbose columns to clean, shortened names (`Log.GDP`, `Life.Freedom`, `avg.gini`). 3. Subsetting the dataset to only include the necessary 6 columns for analysis. 4. Saving the result to `data/processed_data/cleaned_happiness.csv`.
