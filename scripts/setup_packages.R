# Install required packages for the Airfare Prediction project.
# Run this once before running scripts/airfare_analysis.R

required_packages <- c(
  "DBI",
  "RSQLite",
  "broom",
  "tidyverse",
  "gridExtra",
  "caret",
  "glmnet"
)

missing_packages <- required_packages[!required_packages %in% rownames(installed.packages())]

if (length(missing_packages) > 0) {
  install.packages(missing_packages, dependencies = TRUE)
} else {
  message("All required packages are already installed.")
}
