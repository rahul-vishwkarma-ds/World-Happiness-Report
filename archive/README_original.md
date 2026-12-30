# Descriptive Data Analysis: World Happiness Report

**Project 1: Goodbye Germany - A selected analysis of the World Happiness Report**

This repository contains a descriptive statistical analysis of the United Nations World Happiness Report (2005–2018). The project was completed as part of the **Case Studies I** course at **TU Dortmund, Department of Statistics**.

------------------------------------------------------------------------

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Methodology & Research Questions](#-methodology--research-questions)
- [Data Provenance & Codebook](#-data-provenance--codebook)
- [Repository Structure](#-repository-structure)
- [Prerequisites & Installation](#-prerequisites--installation)
- [Usage (Reproducing the Analysis)](#-usage-reproducing-the-analysis)
- [Authors](#-authors)
- [Acknowledgments](#-acknowledgments)

------------------------------------------------------------------------

## 📌 Project Overview

The objective of this project is to analyze the factors influencing happiness and life satisfaction across various countries. The narrative follows a persona ("Paul") attempting to decide where to emigrate based on empirical data rather than intuition.

By applying robust descriptive statistics and visualizations, this project explores how economic, social, and political metrics correlate with the subjective well-being of a nation's citizens.

------------------------------------------------------------------------

## 🎯 Methodology & Research Questions

The analysis is driven by exploratory data analysis (EDA) techniques and correlation studies answering the following core research questions:

1.  **Total Score:** Which countries have the highest/lowest overall life satisfaction scores in 2018? What macro-factors drive these scores?
2.  **Wealth Inequality:** What is the global distribution of wealth inequality (Gini index), and how does it correlate with subjective happiness?
3.  **Data Quality & Missingness:** How do missing values manifest geographically and temporally in the dataset, and what imputation or handling methods are appropriate?
4.  **Targeted Comparisons:** Comparing Hong Kong, China, and Germany based on freedom metrics and GDP to proxy the environment for high-quality Asian food and business opportunities.
5.  **Longitudinal Trends:** Investigating the long-term trends of life satisfaction and GDP (2005–2018) for selected nations like Germany, Afghanistan, and India.

------------------------------------------------------------------------

## 📊 Data Provenance & Codebook

The dataset originates from the **United Nations Sustainable Development Solutions Network**. It combines Gallup World Poll data with macroeconomic indicators.

**Citation:** \> Helliwell, J., Layard, R., & Sachs, J. (2018). *World Happiness Report 2018*. New York: Sustainable Development Solutions Network.

**Core Variables Analyzed:** - `Life.Ladder`: The subjective life satisfaction score (Cantril Ladder, 0-10). - `Log.GDP.per.capita`: The natural log of Gross Domestic Product per capita (purchasing power parity). - `Life.Freedom`: The national average response to the freedom to make life choices. - `avg.gini`: The Gini index representing national wealth inequality.

> **Note on Data Access:** The raw datasets are stored in `data/raw_data/`. All derived cleaning steps are fully documented and reproducible via the provided scripts.

------------------------------------------------------------------------

## 📂 Repository Structure

This project strictly adheres to a standard reproducible scientific computing structure:

``` text
.
├── World-Happiness-Report.Rproj      # RStudio Project File
├── README.md                         # Project documentation
├── data/
│   ├── raw_data/                     # Immutable raw datasets
│   ├── processed_data/               # Cleaned data ready for analysis
│   └── metadata/                     # Data dictionaries and codebooks
├── Rmd/
│   └── ICS_Rahul_Proj_1.Rmd          # Main RMarkdown analysis script
├── scripts/
│   └── Proj_ICS_1.R                  # R scripts and helper functions
├── references/                       # Background literature and methodology papers
│   ├── Ch2+Appendix.pdf
│   ├── WHR+24_Ch0-1.pdf
│   └── references.bib                # Citation bibliography
├── manuscript/                       # LaTeX source code and final paper
└── output/                           # Generated results
    ├── Report_Project_1_Descriptive_Statistical_Analysis_corrected.pdf
    └── figures/                      # Exported plots (scatter, boxplots, line charts)
```

------------------------------------------------------------------------

## 🛠️ Prerequisites & Installation

To run this analysis locally, you will need the following environment:

- **Language:** R (version 4.2.3 or higher recommended)
- **IDE:** RStudio
- **Dependencies:** The following R packages must be installed:

``` r
install.packages(c("dplyr", "ggplot2", "corrplot", "knitr", "rmarkdown"))
```

------------------------------------------------------------------------

## 🚀 Usage (Reproducing the Analysis)

This project is designed for full computational reproducibility.

1.  **Clone the repository** to your local machine.
2.  **Open the Project:** Double-click the `World-Happiness-Report.Rproj` file to open RStudio. This ensures your working directory is automatically set to the project root.
3.  **Execute the Code:** Open `Rmd/ICS_Rahul_Proj_1.Rmd`.
4.  **Generate the Report:** Click the **Knit** button (or run `rmarkdown::render("Rmd/ICS_Rahul_Proj_1.Rmd")` in the console).
5.  **View Outputs:** The knitted HTML/PDF report will be generated alongside the script, and all high-resolution figures will be exported to `output/figures/`.

------------------------------------------------------------------------

## 👨‍💻 Authors

**Rahul Ramesh Vishwkarma** - *Institution:* TU Dortmund University - *Department:* Department of Statistics - *Group:* 17 (Case Studies I) - *Contact:* Please reach out via email for any inquiries regarding this analysis.

------------------------------------------------------------------------

## 📜 License & Usage

This project was developed as an academic assignment for the Case Studies I course at TU Dortmund. It is shared here for portfolio and educational purposes. The underlying data belongs to the UN Sustainable Development Solutions Network.

------------------------------------------------------------------------

## 🙌 Acknowledgments

- **United Nations Sustainable Development Solutions Network** for providing the World Happiness Report datasets.
- Course Instructors and TAs of the *Case Studies I* module at TU Dortmund.
