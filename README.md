# Descriptive Data Analysis: World Happiness Report

**Project 1: Goodbye Germany - A selected analysis of the World Happiness Report**

This repository contains a descriptive statistical analysis of the United Nations World Happiness Report (2005–2018). The project was completed as part of the **Case Studies I** course at **TU Dortmund, Department of Statistics**.

## 📌 Project Overview

The objective of this project is to analyze the factors influencing happiness and life satisfaction across various countries to help a persona ("Paul") decide where to emigrate.

The analysis focuses on several key variables: - `Life.Ladder` (Subjective life satisfaction score) - `Log.GDP.per.capita` (Economic growth) - `Life.Freedom` (Freedom to make life choices) - `avg.gini` (Gini index / wealth inequality)

## 🎯 Key Research Questions

1.  **Total Score:** Which countries have the highest/lowest overall life satisfaction scores in 2018? What factors drive these scores?
2.  **Gini Index:** What is the distribution of wealth inequality (Gini index) among different countries?
3.  **Missing Values:** How do missing values occur in the dataset, and how are they handled?
4.  **Asian Food Comparison:** Comparing Hong Kong, China, and Germany based on freedom and GDP to proxy the environment for high-quality Asian food.
5.  **Trends Over Time:** Investigating the long-term trends of life satisfaction and GDP for specific countries like Germany, Afghanistan, and India.

## 📂 Repository Structure

This project follows a standard R Data Science project structure:

``` text
.
├── .git/
├── .gitignore
├── World-Happiness-Report.Rproj      # RStudio Project File
├── README.md                         # Project documentation
├── Rmd/
│   └── ICS_Rahul_Proj_1.Rmd          # RMarkdown analysis script
├── data/
│   ├── raw_data/                     # Raw dataset
│   ├── processed_data/
│   └── metadata/
├── scripts/
│   └── Proj_ICS_1.R                  # R scripts and helper functions
├── references/                       # Background literature and articles
│   ├── Ch2+Appendix.pdf
│   ├── WHR+24_Ch0-1.pdf
│   ├── WHR19_Ch2A_Appendix1.pdf
│   └── references.bib
├── manuscript/                           # LaTeX source code and final paper
└── output/                          # Generated reports and visualizations
    ├── Report_Project_1_Descriptive_Statistical_Analysis_corrected.pdf
    ├── project_1_eng.pdf             # Original project instructions
    └── figures/                      # Exported plots (scatter, boxplots, line charts)
```

## 🛠️ Technologies & Libraries Used

- **Language:** R (version 4.2.3 or higher recommended)
- **Environment:** RStudio
- **Key Packages:**
  - `dplyr` (Data manipulation)
  - `ggplot2` (Data visualization)
  - `corrplot` (Correlation matrices)
  - `knitr` / `rmarkdown` (Report generation)

## 🚀 How to Run the Analysis

1.  Clone the repository to your local machine.

2.  Open the `World-Happiness-Report.Rproj` file in RStudio. This will automatically set the correct working directory.

3.  Install the required libraries if you haven't already:

    ``` r
    install.packages(c("dplyr", "ggplot2", "corrplot", "knitr"))
    ```

4.  Open `Rmd/ICS_Rahul_Proj_1.Rmd`.

5.  Click the **Knit** button in RStudio to run the code and generate the final output report (HTML or PDF).

## 👨‍💻 Author

**Rahul Ramesh Vishwkarma**\
*TU Dortmund University*\
*Matriculation Number: 236862*\
*Group: 17*
