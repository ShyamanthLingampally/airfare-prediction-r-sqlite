# Airfare Prediction Using R and SQLite

This project predicts average airfare on airline routes using route-level aviation data stored in a SQLite database. The analysis focuses on how distance, passenger demand, market concentration, airport constraints, and Southwest Airlines presence affect average fare.

## Project Objective

The goal is to build a predictive model for average airfare on a new route and estimate how much the fare may change if Southwest Airlines starts serving that route.

## Why This Project Matters

This project is useful from a business analytics perspective because it connects data cleaning, predictive modeling, and business interpretation. It can support aviation consultants, airport authorities, and airline planners who need to estimate route pricing and understand competitive pressure from low-cost carriers.

## Tools and Skills Used

- R
- SQLite
- DBI
- RSQLite
- tidyverse
- ggplot2
- caret
- glmnet
- Stepwise Regression
- Lasso Regression
- RMSE and MAE model evaluation
- Feature engineering
- Data cleaning
- Business interpretation

## Repository Structure

```text
airfare-prediction-r-sqlite/
│
├── README.md
├── PROJECT_SUMMARY.md
├── .gitignore
├── airfare-prediction-r-sqlite.Rproj
│
├── data/
│   └── airfares.db
│
├── scripts/
│   ├── setup_packages.R
│   └── airfare_analysis.R
│
├── docs/
│   └── project_prompt.pdf
│
├── report/
│   ├── airfare_prediction_report.md
│   └── airfare_prediction_report.pdf
│
└── outputs/
    ├── clean_airfares.csv
    ├── data_quality_summary.csv
    ├── correlation_matrix.csv
    ├── categorical_summary.csv
    ├── model_metrics.csv
    ├── new_route_prediction.csv
    └── plots/
```

## Dataset Note

The dataset is stored as a SQLite database file:

```text
data/airfares.db
```

GitHub may show a question mark or may not preview this file directly. That is normal because `.db` files are database files, not spreadsheets. The data can be accessed through R using `RSQLite`.

## How to Run the Project

Open the project in RStudio, then run this once to install packages:

```r
source("scripts/setup_packages.R")
```

Then run the full analysis:

```r
source("scripts/airfare_analysis.R")
```

The script reads the SQLite database, cleans the data, builds the models, compares accuracy, creates plots, predicts airfare for a new route, and writes output files into the `outputs` folder.

## Analysis Workflow

1. Load the `airfares` table from SQLite.
2. Remove airport and city identifier columns that are not needed for modeling.
3. Check duplicate rows and missing values.
4. Convert numeric variables from string format.
5. Convert categorical variables into dummy variables:
   - Vacation route: Yes = 1, No = 0
   - Southwest route: Yes = 1, No = 0
   - Slot-controlled airport: Controlled = 1, Free = 0
   - Gate-constrained airport: Constrained = 1, Free = 0
6. Explore numerical predictors using correlation analysis.
7. Create scatterplots for the strongest predictors of fare.
8. Summarize average fare by categorical variable.
9. Split the data into training and holdout sets.
10. Build a stepwise regression model.
11. Build a Lasso regression model using 5-fold cross-validation.
12. Compare models using RMSE and MAE.
13. Predict average fare for a new route.
14. Estimate fare reduction if Southwest Airlines enters the route.
15. Save model coefficients back into SQLite.

## Output Files

After running the script, the following files are created:

```text
outputs/clean_airfares.csv
outputs/correlation_matrix.csv
outputs/categorical_summary.csv
outputs/stepwise_coefficients.csv
outputs/lasso_coefficients.csv
outputs/lasso_cv_results.csv
outputs/model_metrics.csv
outputs/new_route_prediction.csv
outputs/run_summary.txt
outputs/plots/fare_vs_top_predictors.png
outputs/plots/lasso_cv_rmse.png
```

## Business Interpretation

The model helps estimate fare levels on a potential new route. It also quantifies the effect of Southwest Airlines entering the route by comparing predicted fare when Southwest is not present versus when Southwest is present.

## Resume Bullet

**Airfare Prediction Using R and SQLite** — Built an end-to-end predictive analytics project using R and SQLite to estimate airline route fares. Cleaned and transformed route-level data, engineered dummy variables, compared stepwise and Lasso regression models using RMSE and MAE, and estimated the pricing impact of Southwest Airlines entering a route.

## Author

Shyamanth Lingampally  
MS Business Analytics


## Included Output Files

This repository already includes generated output files so the GitHub project does not look empty on upload. The `scripts/airfare_analysis.R` file can be rerun in RStudio to regenerate the same type of outputs.

Key included files:

- `outputs/model_metrics.csv`
- `outputs/new_route_prediction.csv`
- `outputs/stepwise_coefficients.csv`
- `outputs/lasso_coefficients.csv`
- `outputs/plots/fare_vs_distance.png`
- `outputs/plots/fare_vs_coupon.png`
- `outputs/plots/correlation_with_fare.png`
- `outputs/plots/average_fare_by_southwest.png`
- `outputs/plots/lasso_cv_rmse.png`
- `report/airfare_prediction_report.pdf`
