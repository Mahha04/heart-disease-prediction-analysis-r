
# ==============================================================================
# Project: Heart Disease Prediction and Statistical Analysis
# Environment: R / RStudio
# Description: Exploratory Data Analysis, K-Means Clustering, and Decision Tree
# ==============================================================================

# 1. Install & Load Required Packages
required_packages <- c("ggplot2", "corrplot", "cluster", "rpart", "rpart.plot", "caret", "dplyr")
new_packages <- required_packages[!(required_packages %in% installed.packages()[, "Package"])]
if (length(new_packages)) install.packages(new_packages)

library(ggplot2)
library(corrplot)
library(cluster)
library(rpart)
library(rpart.plot)
library(caret)
library(dplyr)

# ------------------------------------------------------------------------------
# 2. Data Loading & Inspection
# ------------------------------------------------------------------------------
data_path <- "Heart Prediction Quantum Dataset (1).csv"
df <- read.csv(data_path, header = TRUE, stringsAsFactors = TRUE)

cat("--- Dataset Dimensions ---\n")
print(dim(df))

cat("\n--- Dataset Structure ---\n")
str(df)

cat("\n--- Summary Statistics ---\n")
summary(df)

# Check for missing values
cat("\n--- Missing Values Count ---\n")
print(colSums(is.na(df)))

# ------------------------------------------------------------------------------
# 3. Exploratory Data Analysis (EDA) & Visualizations
# ------------------------------------------------------------------------------

# Identify numeric columns for statistical analysis
num_cols <- sapply(df, is.numeric)
numeric_df <- df[, num_cols]

# A. Correlation Matrix
cor_matrix <- cor(na.omit(numeric_df))
corrplot(cor_matrix, method = "color", type = "upper", 
         tl.col = "black", tl.srt = 45, addCoef.col = "black",
         number.cex = 0.7, title = "Correlation Matrix", mar = c(0,0,1,0))

# B. Target Distribution (Pie Chart)
if ("target" %in% colnames(df) || "HeartDisease" %in% colnames(df)) {
  target_var <- ifelse("target" %in% colnames(df), "target", "HeartDisease")
  target_counts <- table(df[[target_var]])
  pie(target_counts, labels = paste(names(target_counts), "\n", target_counts),
      col = c("#4CAF50", "#FF5722"), main = "Heart Disease Class Distribution")
}

# ------------------------------------------------------------------------------
# 4. Unsupervised Learning: K-Means Clustering (k = 2, 3, 4, 5)
# ------------------------------------------------------------------------------
# Scale numeric features for clustering
scaled_data <- scale(na.omit(numeric_df))

set.seed(42)
k_values <- c(2, 3, 4, 5)

for (k in k_values) {
  kmeans_model <- kmeans(scaled_data, centers = k, nstart = 25)
  cat(sprintf("\n--- K-Means Clustering Results (k = %d) ---\n", k))
  print(table(kmeans_model$cluster))
  
  # Plot cluster visualization
  clusplot(scaled_data, kmeans_model$cluster, color = TRUE, shade = TRUE, 
           labels = 2, lines = 0, main = paste("K-Means Clustering with k =", k))
}

# ------------------------------------------------------------------------------
# 5. Supervised Learning: Decision Tree Classification
# ------------------------------------------------------------------------------
# Set target variable as factor
target_col <- ifelse("target" %in% colnames(df), "target", colnames(df)[ncol(df)])
df[[target_col]] <- as.factor(df[[target_col]])

# Train/Test Split (80% Train, 20% Test)
set.seed(123)
train_idx <- createDataPartition(df[[target_col]], p = 0.8, list = FALSE)
train_data <- df[train_idx, ]
test_data  <- df[-train_idx, ]

# Train Decision Tree Model
formula_str <- as.formula(paste(target_col, "~ ."))
tree_model <- rpart(formula_str, data = train_data, method = "class", 
                    control = rpart.control(cp = 0.01, minsplit = 10))

# Plot Decision Tree
rpart.plot(tree_model, type = 4, extra = 104, under = TRUE, 
           main = "Heart Disease Decision Tree Model", box.palette = "RdBu")

# Model Predictions & Evaluation
predictions <- predict(tree_model, test_data, type = "class")
conf_matrix <- confusionMatrix(predictions, test_data[[target_col]])

cat("\n================ Model Evaluation ================\n")
print(conf_matrix)
