# Project Summary: Airfare Prediction Using R and SQLite

## Business Problem

An aviation consulting firm wants to predict average airfare on airline routes and understand how market factors influence fare levels. A key business question is whether the presence of Southwest Airlines, a low-cost carrier, reduces average fare on a route.

## Dataset

The project uses route-level airline fare data stored in a SQLite database. The data contains route characteristics such as distance, passenger volume, market concentration, income, population, airport congestion indicators, and whether Southwest Airlines serves the route.

## Methods

The analysis uses a full data workflow:

1. Read data from SQLite into R.
2. Remove non-modeling columns such as airport codes and city names.
3. Check duplicates and missing values.
4. Convert numeric fields from strings into usable numeric columns.
5. Convert binary categorical fields into dummy variables.
6. Explore correlations with average fare.
7. Compare stepwise regression and Lasso regression.
8. Evaluate models using RMSE and MAE.
9. Predict fare for a new route.
10. Estimate the fare reduction if Southwest enters the route.
11. Save model coefficients back into the database.

## Recruiter-Friendly Talking Point

Built an end-to-end predictive analytics project in R using a SQLite database. Cleaned route-level airline data, engineered features, compared stepwise and Lasso regression models, measured accuracy with RMSE and MAE, and estimated the business impact of Southwest Airlines entering a route.
