sink("Results.txt")
#part 1 from (1-6)
#1.Read the data
data_raw = read.csv("Heart Prediction Quantum Dataset (1).csv")
heart_data = data_raw

#Check for missing values in the dataset. And if there is any missing variable handle it:
has_na = any(is.na(heart_data)) #return T OR F
if (has_na) #if T 
{
  # the number of columns that has a missing values 
  missing.counts = colSums(is.na(heart_data))
  print("Missing Values Counts:")
  print(missing.counts)
  #process data clean
  data_clean = na.omit(heart_data)
} else { #if F there isn't any missing variable
  data_clean = heart_data
}

#--------------------------------------------------------------------------------
#2.Check for class distribution:
#Converting Classes to factors
data_clean$HeartDisease = as.factor(data_clean$HeartDisease)
levels_ = levels(data_clean$HeartDisease)
print("Levels of Heart Disease:")
print(levels_)

#Renaming levels of Diagnosis Column
summary_ = summary(data_clean$HeartDisease)
print("Summary of Heart Disease Classes:")
print(summary_)

#Percentage of Heart Disease classes
round_ = round(prop.table(table(data_clean$HeartDisease))*100, 2)
print("Percentage of Heart Disease classes:")
print(round_)

summaryy = summary(heart_data)
print("Summary of Heart Disease Classes:")
print(summaryy)

#--------------------------------------------------------------------------------
#3. Creat Attribute Statistics:
#Min: Max: Average: Std.Dev: Q1: Q3
#determine the columns 1:6 without HeartDisease columns
numeric.columns = data_clean[,1:6]
attribute.Statistics = apply(numeric.columns, 2, function(x) {
  c(Min = min(x), Max = max(x), Average = mean(x), 
    Std.Dev = sd(x), Q1 = quantile(x, 0.25), Q3 = quantile(x, 0.75))
})
#create a data frame with required statistics for all attributes.
attribute.StatisticsDF = as.data.frame(t(attribute.Statistics))
print("Attribute Statistics:")
print(attribute.StatisticsDF)

#--------------------------------------------------------------------------------
#4.Creat visulaization for all attributes.

if(!require(ggplot2)) install.packages("ggplot2")
library(ggplot2)
numeric_data = data_clean[, 1:6]
numeric_names = colnames(numeric_data)

# 1.Histograms
png("Histograms.png", width=1000, height=800)
par(mfrow=c(2, 3)) 
for(name in numeric_names) {
  hist(numeric_data[[name]],  main=paste("Histogram of", name), xlab=name, col="lightblue", border="white")
}
dev.off()

# Two-variable histograms
png("Two_Variable_Histogram.png", width=800, height=600)
p1 = ggplot(data_clean, aes(x=Age, y=BloodPressure)) +
  geom_bin2d(bins = 30) + scale_fill_gradient(low = "blue", high = "red") + 
  theme_minimal() + labs(title = "Two-variable Histogram: Age vs Blood Pressure", x = "Age", y = "Blood Pressure", fill = "Count")
print(p1)
dev.off()

# Box plots
png("Boxplots.png", width=1000, height=800)
par(mfrow=c(2, 3))
for(name in numeric_names) {
  boxplot(numeric_data[[name]], main=paste("Boxplot of", name), col="purple", horizontal=TRUE)
}
dev.off()

# pie charts
png("Pie_Chart.png", width=600, height=600)
class_counts <- table(data_clean$HeartDisease)
pie(class_counts, labels = paste(names(class_counts), "\n", round(prop.table(class_counts)*100, 1), "%"),
    main="Heart Disease Distribution", col=c("purple", "pink"))
dev.off()

#Percentile plots
png("Percentile_Plots.png", width=800, height=600)
p2 = ggplot(data_clean, aes(x=Age)) +
  stat_ecdf(geom = "step", color="lightblue", linewidth=1) +
  theme_minimal() + labs(title = "Percentile Plot (ECDF) for Age",
                         x = "Age", y = "Percentile (Cumulative Probability)")
print(p2)
dev.off()

#--------------------------------------------------------------------------------
#5.Correlation Matrix

if(!require(corrplot)) install.packages("corrplot")
library(corrplot)
png("correlation_matrix.png")
cor_matrix = cor(numeric_data)
corrplot(cor_matrix, method="color", type="upper", addCoef.col="black", tl.col="black")
dev.off()

#--------------------------------------------------------------------------------
#6. scatterplotMatrix

if(!require(car)) install.packages("car")
library(car)

png("Scatterplot_Matrix.png", width=1200, height=1200)
# Merge the two drawings into one matrix for example
scatterplotMatrix(heart_data[, 2:6], main="Scatterplot Matrix (Variables 2 to 6)")
dev.off()

#--------------------------------------------------------------------------------
#part 2 :K-means
scaled_data = scale(numeric_data) 
set.seed(123)
if(!require(cluster)) install.packages("cluster")
library(cluster)

for (k in c(2, 3, 4, 5)) { # For the values required in the assignment
  k_model = kmeans(scaled_data, centers = k)
  png(paste0("kmeans_k", k, ".png"))
  clusplot(scaled_data, k_model$cluster, color=TRUE, shade=TRUE, labels=2, lines=0, main=paste("K-Means K =", k))
  dev.off()
}

#--------------------------------------------------------------------------------
#Part 3: Supervised Learning

if(!require(e1071)) install.packages("e1071")
if(!require(rpart)) install.packages("rpart")
if(!require(class)) install.packages("class")
if(!require(caret)) install.packages("caret")
if(!require(rpart.plot)) install.packages("rpart.plot")

library(caret)
library(e1071)  
library(rpart)  
library(rpart.plot)
library(class)  

#  Data to training and testing 
set.seed(123)
trainIndex = createDataPartition(data_clean$HeartDisease, p = .8, list = FALSE)
train_data = data_clean[trainIndex, ]
test_data  = data_clean[-trainIndex, ]

# 1. Naive Bayes
nb_model = naiveBayes(HeartDisease ~ ., data = train_data)
nb_predictions = predict(nb_model, test_data)

# 2. Decision Tree 
dt_model = rpart(HeartDisease ~ ., data = train_data, method = "class")
dt_predictions = predict(dt_model, test_data, type = "class")

png("Decision_Tree.png")
rpart.plot(dt_model, main="Decision Tree for Heart Disease")
dev.off()

# 3. KNN
train_knn = train_data[, 1:6]
test_knn = test_data[, 1:6]
train_knn_scaled = scale(train_knn)
test_knn_scaled = scale(test_knn, center = attr(train_knn_scaled, "scaled:center"), scale = attr(train_knn_scaled, "scaled:scale"))
knn_predictions = knn(train_knn_scaled, test_knn_scaled, cl = train_data$HeartDisease, k = 5)

# 4. SVM
svm_model = svm(HeartDisease ~ ., data = train_data, kernel = "radial")
svm_predictions = predict(svm_model, test_data)

#  To calculate metrics (required in the table )
calculate.metrics = function(actual, predicted) {
  cm = confusionMatrix(predicted, actual)
  acc = cm$overall['Accuracy']
  err = 1 - acc
  prec = cm$byClass['Precision']
  rec = cm$byClass['Recall']
  f1 = cm$byClass['F1']
  return(c(Accuracy = acc, Error = err, Precision = prec, Recall = rec, F_Measure = f1))
}

# do the Comparison Table
results.table = rbind(
  Naive.Bayes = calculate.metrics(test_data$HeartDisease, nb_predictions),
  Decision.Tree = calculate.metrics(test_data$HeartDisease, dt_predictions),
  KNN = calculate.metrics(test_data$HeartDisease, knn_predictions),
  SVM = calculate.metrics(test_data$HeartDisease, svm_predictions)
)

print("Final Model Comparison Table:")
print(round(results.table, 4))

sink()