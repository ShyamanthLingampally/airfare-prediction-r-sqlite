# Airfare Prediction Using R and SQLite

## Executive Summary

This project predicts average airline fares on route-level aviation data stored in a SQLite database. The analysis cleans the data, transforms categorical variables, studies correlations, compares stepwise regression and Lasso regression, and estimates how fare may change if Southwest Airlines enters a route.

## Business Question

An aviation consulting firm wants to estimate average fares on new or underserved routes. A key question is whether low-cost carrier competition, represented by Southwest Airlines, lowers average fare.

## Dataset Overview

- Original rows: 638
- Original columns: 18
- Final modeling rows: 586
- Final modeling columns: 14
- Duplicate rows removed: 52
- Rows with missing values: 0

The original identifier columns were removed before modeling: S_CODE, S_CITY, E_CODE, and E_CITY.

## Feature Engineering

Numerical fields were converted from string format into numeric values. Binary categorical variables were converted into 0/1 dummy variables:

- VACATION: Yes = 1, No = 0
- SW: Yes = 1, No = 0
- SLOT: Controlled = 1, Free = 0
- GATE: Constrained = 1, Free = 0

## Exploratory Analysis

The two strongest numerical predictors of FARE by absolute correlation were **DISTANCE** and **COUPON**.

Generated plots are stored in `outputs/plots/`:

- `fare_vs_distance.png`
- `fare_vs_coupon.png`
- `correlation_with_fare.png`
- `average_fare_by_southwest.png`
- `lasso_cv_rmse.png`

## Modeling Approach

Two regression approaches were compared:

1. **Stepwise Regression** - used for interpretable predictor selection.
2. **Lasso Regression** - used with cross-validation to penalize weaker predictors and reduce overfitting.

The saved stepwise model retained these predictors:

VACATION, SW, HI, E_INCOME, S_POP, E_POP, SLOT, GATE, DISTANCE, PAX

## Model Performance

| model               |   RMSE_train |   MAE_train |   RMSE_holdout |   MAE_holdout |
|:--------------------|-------------:|------------:|---------------:|--------------:|
| Stepwise Regression |      35.4095 |     27.4838 |        36.3523 |       28.9664 |
| Lasso Regression    |      35.2706 |     27.4479 |        36.4646 |       28.9508 |

## New Route Prediction

The final model was used to estimate fare for a new route with the required route characteristics.

| scenario                 |   estimated_value |
|:-------------------------|------------------:|
| Without Southwest        |          248.14   |
| With Southwest           |          206.935  |
| Estimated Fare Reduction |           41.2056 |

## Business Interpretation

The model estimates that Southwest Airlines entering the route may reduce the average fare by approximately **$41.21**. This supports the idea that low-cost carrier competition can place downward pressure on average route fares.

## Repository Outputs

Important generated files include:

- `outputs/model_metrics.csv`
- `outputs/stepwise_coefficients.csv`
- `outputs/lasso_coefficients.csv`
- `outputs/new_route_prediction.csv`
- `outputs/plots/`
- `report/airfare_prediction_report.pdf`

## Resume Bullet

Built an end-to-end airfare prediction project using R and SQLite, cleaning route-level data, engineering dummy variables, comparing stepwise and Lasso regression models, evaluating RMSE and MAE, and estimating the pricing impact of Southwest Airlines entering a route.
