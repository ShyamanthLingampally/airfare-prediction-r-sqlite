# Airfare Prediction Using R and SQLite
# Author: Shyamanth Lingampally
# Purpose: Clean airline route data, build stepwise and Lasso regression models,
# compare predictive accuracy, and estimate the airfare impact of Southwest Airlines.

required_packages <- c("DBI", "RSQLite", "broom", "tidyverse", "gridExtra", "caret", "glmnet")
missing_packages <- required_packages[!required_packages %in% rownames(installed.packages())]
if (length(missing_packages) > 0) {
  stop(
    paste0(
      "Missing packages: ", paste(missing_packages, collapse = ", "),
      "\nRun source('scripts/setup_packages.R') first."
    )
  )
}

library(DBI)
library(RSQLite)
library(broom)
library(tidyverse)
library(gridExtra)
library(caret)
library(glmnet)

# Locate project root when running from RStudio or using Rscript.
args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)

if (length(file_arg) > 0) {
  current_file <- normalizePath(sub("^--file=", "", file_arg[1]))
  project_dir <- dirname(dirname(current_file))
} else {
  project_dir <- getwd()
  if (!file.exists(file.path(project_dir, "data", "airfares.db"))) {
    # Helpful fallback when the script is sourced while the working directory is scripts/
    possible_parent <- dirname(project_dir)
    if (file.exists(file.path(possible_parent, "data", "airfares.db"))) {
      project_dir <- possible_parent
    }
  }
}

data_path <- file.path(project_dir, "data", "airfares.db")
outputs_dir <- file.path(project_dir, "outputs")
plots_dir <- file.path(outputs_dir, "plots")
dir.create(outputs_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(plots_dir, showWarnings = FALSE, recursive = TRUE)

if (!file.exists(data_path)) {
  stop("Could not find data/airfares.db. Make sure the database is stored inside the data folder.")
}

# 1. Read the airfares table from SQLite.
connection <- dbConnect(RSQLite::SQLite(), dbname = data_path)
raw_airfares <- dbReadTable(connection, "airfares")

# 2. Remove route identifier fields that are not used for modeling.
airfares_model_df <- raw_airfares %>%
  select(-S_CODE, -S_CITY, -E_CODE, -E_CITY)

# 3. Clean data: duplicate check, missing-value check, type conversion.
duplicate_count <- sum(duplicated(airfares_model_df))
clean_airfares <- airfares_model_df %>% distinct()
missing_rows_count <- sum(!complete.cases(clean_airfares))

if (missing_rows_count > 0) {
  clean_airfares <- clean_airfares %>% drop_na()
}

numeric_variables <- c(
  "COUPON", "NEW", "HI", "S_INCOME", "E_INCOME",
  "S_POP", "E_POP", "PAX", "DISTANCE", "FARE"
)

clean_airfares <- clean_airfares %>%
  mutate(across(all_of(numeric_variables), ~ as.numeric(trimws(as.character(.x))))) %>%
  mutate(
    VACATION = if_else(trimws(as.character(VACATION)) == "Yes", 1, 0),
    SW = if_else(trimws(as.character(SW)) == "Yes", 1, 0),
    SLOT = if_else(trimws(as.character(SLOT)) == "Controlled", 1, 0),
    GATE = if_else(trimws(as.character(GATE)) == "Constrained", 1, 0)
  )

write.csv(clean_airfares, file.path(outputs_dir, "clean_airfares.csv"), row.names = FALSE)

# 4. Correlation analysis for numerical predictors and fare.
correlation_matrix <- cor(clean_airfares[, numeric_variables], use = "complete.obs")
write.csv(correlation_matrix, file.path(outputs_dir, "correlation_matrix.csv"))

top_predictors <- sort(abs(correlation_matrix["FARE", ]), decreasing = TRUE)
top_predictors <- top_predictors[names(top_predictors) != "FARE"][1:2]

plot_1 <- ggplot(clean_airfares, aes(x = .data[[names(top_predictors)[1]]], y = FARE)) +
  geom_point(alpha = 0.55) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = paste("FARE vs", names(top_predictors)[1]),
    x = names(top_predictors)[1],
    y = "Average Fare"
  ) +
  theme_minimal()

plot_2 <- ggplot(clean_airfares, aes(x = .data[[names(top_predictors)[2]]], y = FARE)) +
  geom_point(alpha = 0.55) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = paste("FARE vs", names(top_predictors)[2]),
    x = names(top_predictors)[2],
    y = "Average Fare"
  ) +
  theme_minimal()

combined_plot <- gridExtra::arrangeGrob(plot_1, plot_2, ncol = 2)
ggsave(
  filename = file.path(plots_dir, "fare_vs_top_predictors.png"),
  plot = combined_plot,
  width = 12,
  height = 5,
  dpi = 300
)

# 5. Categorical summary: percentage of routes and average fare by category.
categorical_variables <- c("VACATION", "SW", "SLOT", "GATE")

categorical_summary <- map_dfr(categorical_variables, function(var_name) {
  clean_airfares %>%
    group_by(category = .data[[var_name]]) %>%
    summarise(
      route_count = n(),
      percentage_of_routes = round(n() / nrow(clean_airfares) * 100, 2),
      average_fare = round(mean(FARE, na.rm = TRUE), 2),
      .groups = "drop"
    ) %>%
    mutate(variable = var_name) %>%
    select(variable, category, route_count, percentage_of_routes, average_fare)
})

write.csv(categorical_summary, file.path(outputs_dir, "categorical_summary.csv"), row.names = FALSE)

# 6. Train/holdout split.
set.seed(1)
idx <- createDataPartition(clean_airfares$FARE, p = 0.6, list = FALSE)
train.df <- clean_airfares[idx, ]
holdout.df <- clean_airfares[-idx, ]

# 7. Stepwise regression.
full_lm <- lm(FARE ~ ., data = train.df)
model.stepwise <- step(full_lm, direction = "both", trace = 0)
stepwise_coefficients <- broom::tidy(model.stepwise)
write.csv(stepwise_coefficients, file.path(outputs_dir, "stepwise_coefficients.csv"), row.names = FALSE)

selected_predictors <- names(coef(model.stepwise))[-1]
excluded_predictors <- setdiff(names(train.df)[names(train.df) != "FARE"], selected_predictors)

# Save stepwise coefficients back into SQLite.
dbWriteTable(connection, "model_coefficients", stepwise_coefficients, overwrite = TRUE)

# 8. Lasso regression with 5-fold cross validation.
x_train <- model.matrix(FARE ~ ., data = train.df)[, -1]
y_train <- train.df$FARE
set.seed(1)
model.lasso <- cv.glmnet(x_train, y_train, alpha = 1, family = "gaussian", nfolds = 5)

lasso_coefficients <- as.matrix(coef(model.lasso, s = "lambda.min")) %>%
  as.data.frame() %>%
  rownames_to_column("term") %>%
  rename(coefficient = 2) %>%
  filter(coefficient != 0)
write.csv(lasso_coefficients, file.path(outputs_dir, "lasso_coefficients.csv"), row.names = FALSE)

lasso_cv_results <- data.frame(
  lambda = model.lasso$lambda,
  rmse = sqrt(model.lasso$cvm),
  rmse_upper = sqrt(model.lasso$cvup),
  rmse_lower = sqrt(model.lasso$cvlo),
  nonzero_coefficients = model.lasso$nzero
)
write.csv(lasso_cv_results, file.path(outputs_dir, "lasso_cv_results.csv"), row.names = FALSE)

lasso_cv_plot <- ggplot(lasso_cv_results, aes(x = lambda, y = rmse)) +
  geom_line() +
  geom_point() +
  scale_x_log10() +
  labs(
    title = "Lasso Cross-Validation RMSE by Lambda",
    x = "Lambda (log scale)",
    y = "Cross-Validation RMSE"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(plots_dir, "lasso_cv_rmse.png"),
  plot = lasso_cv_plot,
  width = 8,
  height = 5,
  dpi = 300
)

# 9. Model accuracy comparison.
x_holdout <- model.matrix(FARE ~ ., data = holdout.df)[, -1]

stepwise_train_predictions <- predict(model.stepwise, newdata = train.df)
stepwise_holdout_predictions <- predict(model.stepwise, newdata = holdout.df)

lasso_train_predictions <- as.numeric(predict(model.lasso, s = "lambda.min", newx = x_train))
lasso_holdout_predictions <- as.numeric(predict(model.lasso, s = "lambda.min", newx = x_holdout))

metrics <- data.frame(
  model = c("Stepwise Regression", "Lasso Regression"),
  RMSE_train = c(
    RMSE(stepwise_train_predictions, train.df$FARE),
    RMSE(lasso_train_predictions, train.df$FARE)
  ),
  MAE_train = c(
    MAE(stepwise_train_predictions, train.df$FARE),
    MAE(lasso_train_predictions, train.df$FARE)
  ),
  RMSE_holdout = c(
    RMSE(stepwise_holdout_predictions, holdout.df$FARE),
    RMSE(lasso_holdout_predictions, holdout.df$FARE)
  ),
  MAE_holdout = c(
    MAE(stepwise_holdout_predictions, holdout.df$FARE),
    MAE(lasso_holdout_predictions, holdout.df$FARE)
  )
)
write.csv(metrics, file.path(outputs_dir, "model_metrics.csv"), row.names = FALSE)

# 10. Predict average fare for the requested new route.
new_route_no_sw <- data.frame(
  COUPON = 1.202,
  NEW = 3,
  VACATION = 0,
  SW = 0,
  HI = 4442.141,
  S_INCOME = 28760,
  E_INCOME = 27664,
  S_POP = 4557004,
  E_POP = 3195503,
  SLOT = 0,
  GATE = 0,
  PAX = 12782,
  DISTANCE = 1976
)

predicted_fare_no_sw <- as.numeric(predict(model.stepwise, newdata = new_route_no_sw))

new_route_with_sw <- new_route_no_sw
new_route_with_sw$SW <- 1
predicted_fare_with_sw <- as.numeric(predict(model.stepwise, newdata = new_route_with_sw))
fare_reduction_from_sw <- predicted_fare_no_sw - predicted_fare_with_sw

route_prediction <- data.frame(
  scenario = c("Without Southwest", "With Southwest", "Estimated Fare Reduction"),
  estimated_value = c(predicted_fare_no_sw, predicted_fare_with_sw, fare_reduction_from_sw)
)
write.csv(route_prediction, file.path(outputs_dir, "new_route_prediction.csv"), row.names = FALSE)

# 11. Create a plain-English run summary.
summary_lines <- c(
  "Airfare Prediction Using R and SQLite",
  "=====================================",
  "",
  paste("Raw rows:", nrow(raw_airfares)),
  paste("Rows after removing non-modeling columns:", nrow(airfares_model_df)),
  paste("Duplicate rows removed:", duplicate_count),
  paste("Rows with missing values:", missing_rows_count),
  paste("Final modeling rows:", nrow(clean_airfares)),
  "",
  paste("Top numerical predictors of FARE by absolute correlation:", paste(names(top_predictors), collapse = ", ")),
  paste("Stepwise selected predictors:", paste(selected_predictors, collapse = ", ")),
  paste("Stepwise excluded predictors:", ifelse(length(excluded_predictors) == 0, "None", paste(excluded_predictors, collapse = ", "))),
  "",
  paste("Predicted fare without Southwest:", round(predicted_fare_no_sw, 2)),
  paste("Predicted fare with Southwest:", round(predicted_fare_with_sw, 2)),
  paste("Estimated fare reduction from Southwest:", round(fare_reduction_from_sw, 2)),
  "",
  "Output files created:",
  "- outputs/clean_airfares.csv",
  "- outputs/correlation_matrix.csv",
  "- outputs/categorical_summary.csv",
  "- outputs/stepwise_coefficients.csv",
  "- outputs/lasso_coefficients.csv",
  "- outputs/lasso_cv_results.csv",
  "- outputs/model_metrics.csv",
  "- outputs/new_route_prediction.csv",
  "- outputs/plots/fare_vs_top_predictors.png",
  "- outputs/plots/lasso_cv_rmse.png"
)
writeLines(summary_lines, file.path(outputs_dir, "run_summary.txt"))

print(metrics)
print(route_prediction)
message("Analysis complete. Check the outputs folder for results.")

dbDisconnect(connection)
