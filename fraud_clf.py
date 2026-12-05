#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Tue Nov 25 21:06:46 2025

@author: Quentin
"""

import pandas as pd # Pandas for data reading and manipulation
import numpy as np # Numpy for mathematical calculation and manipulating arrays
from sklearn import metrics # Scikit Learn metrics for computing confusion matrices and accuracy scores
from sklearn import model_selection # Scikit Learn model_selection to apply K-Fold cross validation
from sklearn import neighbors # Scikit Learn neighbors for creating a KNN
from sklearn import linear_model # Scikit Learn linear model for creating a Perceptron
from sklearn import tree # Scikit Learn tree for creating a decision tree
import matplotlib.pyplot as plt
from datetime import datetime # datetime to create timestamps

# Get data to python
path = '/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/credit_card_fraud.csv'

df=pd.read_csv(path)

# Define Features and labels
features = df.drop('is_fraud',axis=1)
target = df['is_fraud']

# Feature Engineering

# Transaction time
features['trans_date_trans_time'] = pd.to_datetime(features['trans_date_trans_time'])

features['trans_date_year'] = features['trans_date_trans_time'].dt.strftime('%Y')
features['trans_date_year'] = features['trans_date_year'].astype(int)

features['trans_date_month'] = features['trans_date_trans_time'].dt.strftime('%m')
features['trans_date_month'] = features['trans_date_trans_time'].astype(int)

features['trans_date_day'] = features['trans_date_trans_time'].dt.strftime('%d')
features['trans_date_day'] = features['trans_date_trans_time'].astype(int)

features['trans_date_hour'] = features['trans_date_trans_time'].dt.strftime('%H')
features['trans_date_hour'] = features['trans_date_trans_time'].astype(int)
                                       
features['trans_date_minute'] = features['trans_date_trans_time'].dt.strftime('%M')
features['trans_date_minute'] = features['trans_date_trans_time'].astype(int)

features['trans_date_second'] = features['trans_date_trans_time'].dt.strftime('%S')
features['trans_date_second'] = features['trans_date_trans_time'].astype(int)

features=features.drop('trans_date_trans_time',axis=1)

# DOB
features['dob'] = pd.to_datetime(features['dob'])

features['dob_year'] = features['dob'].dt.strftime('%Y')
features['dob_year'] = features['dob_year'].astype(int)

features['dob_month'] = features['dob'].dt.strftime('%m')
features['dob_month'] = features['dob_month'].astype(int)

features['dob_day'] = features['dob'].dt.strftime('%d')
features['dob_day'] = features['dob_day'].astype(int)

features=features.drop('dob',axis=1)

# Categories

#get all categorical columns
cat_columns = features.select_dtypes(['object']).columns

#convert all categorical columns to numeric
features[cat_columns] = features[cat_columns].apply(lambda x: pd.factorize(x)[0])

# Trans_num
features=features.drop('trans_num',axis=1)


print('preprocessing done')

# Create classifier instance

# clf = neighbors.KNeighborsClassifier(n_neighbors=5, metric='minkowski') # Low precision (0.15) not suitable for use
# clf = linear_model.Perceptron() # 0 precision not suitable for use
clf = tree.DecisionTreeClassifier(criterion='entropy')

# Split set into training set (80% of data) and test set (20% of data) with n sample of data
test_features, train_features, test_labels, train_labels = model_selection.train_test_split(features,
                                                                                            target,
                                                                                            test_size=0.8,
                                                                                            random_state=0,
                                                                                            stratify=target)
# Start timer
perf_start = datetime.now()
# Train Classifier
clf.fit(train_features, train_labels)
print('training done')
# Make predictions
preds = clf.predict(test_features)
print('predictions done')
# Stop timer
perf_end = datetime.now()
# Get Confusion Matrix
confusion_matrix = metrics.confusion_matrix(test_labels, preds)

# Compute score metrics
accuracy = metrics.accuracy_score(test_labels, preds)
print('Accuracy score: ',accuracy)
precision = metrics.precision_score(test_labels, preds)
print('Precision score: ',precision)
recall = metrics.recall_score(test_labels, preds)
print('Recall score: ',recall)
f1 = metrics.f1_score(test_labels, preds)
print('F1 Score: ',f1)
perf_time = perf_end-perf_start
print('Classifier performance time: ',perf_time.total_seconds())

# Plot Confusion matrix
disp = metrics.ConfusionMatrixDisplay(confusion_matrix=confusion_matrix,
                              display_labels=clf.classes_)
disp.plot()
plt.show()

# Create Clasifier metrics df
ml_df = pd.DataFrame({"Model":["Decision Tree"],
                      "Accuracy":[accuracy],
                      "Precision":[precision],
                      "Recall":[recall],
                      "F1 Score":[f1],
                      "True Negatives":[confusion_matrix[0][0]],
                      "False Negatives":[confusion_matrix[1][0]],
                      "False Positives":[confusion_matrix[0][1]],
                      "True Positives":[confusion_matrix[1][1]],
                      "Performance time":[perf_time.total_seconds()]
                      })

# Output Clasifier metrics df
ml_df.to_csv('ml_df.csv')


# Create False Negatives df
preds_df=df.iloc[test_features.index]
preds_df['preds'] = preds
fn_df = preds_df[(preds_df['preds']==0) & (preds_df['is_fraud']==1)]

# Output False Negatives df
fn_df.to_csv('fn_df.csv')
