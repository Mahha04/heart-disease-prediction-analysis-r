# Heart Disease Prediction and Statistical Analysis in R

## Description
A comprehensive data mining and statistical learning project built in R to analyze cardiovascular risk factors and predict heart disease occurrences. The pipeline covers exploratory data analysis (EDA), unsupervised patient segmentation via K-Means clustering, and supervised predictive modeling using Decision Trees.

## Features and Methodology
- Exploratory Data Analysis (EDA): Evaluated feature distributions, percentile plots, and correlation matrices to identify significant clinical indicators.
- Unsupervised Segmentation: Applied K-Means clustering across multiple cluster values (k = 2, 3, 4, 5) to uncover latent patient risk groups based on physiological attributes.
- Predictive Modeling: Trained and evaluated a Decision Tree classification model for automated clinical decision support and risk stratification.
- Statistical Diagnostics: Generated comparative boxplots, two-variable histograms, and scatterplot matrices to diagnose collinearity and feature importance.

## Technical Specifications
- Language: R
- Libraries & Packages: stats, ggplot2, rpart, rpart.plot, cluster, corrplot
- Key Techniques: Decision Trees, K-Means Clustering, Supervised & Unsupervised Learning, Feature Correlation

## Project Structure
- heart_disease_analysis.R: Primary R script containing the preprocessing, modeling, and plotting routines.
- Heart Prediction Quantum Dataset (1).csv: Input clinical dataset containing patient health indicators.
- Results.txt: Model evaluation outputs and summary metrics.

## Visualizations & Model Evaluation

### 1. Decision Tree Architecture
![Decision Tree](Decision_Tree.png)

### 2. Feature Correlation Heatmap
![Correlation Matrix](correlation_matrix.png)

### 3. Patient Clustering (K-Means)
![K-Means k=2](kmeans_k2.png)
![K-Means k=3](kmeans_k3.png)
![K-Means k=4](kmeans_k4.png)
![K-Means k=5](kmeans_k5.png)

### 4. Exploratory Data Distributions
![Boxplots](Boxplots.png)
![Histograms](Histograms.png)
![Scatterplot Matrix](Scatterplot_Matrix.png)
![Percentile Plots](Percentile_Plots.png)
