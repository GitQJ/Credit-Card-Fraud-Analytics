# Credit-Card-Fraud-Analytics
Credit Card Fraud Analytics: Decision Tree Classifier, R Shiny vs Tableau Dashboards &amp; Hybrid Rules | Python, R, Tableau

Built the same fraud dashboard in R Shiny and Tableau on 339,607 credit card transactions (0.52% fraud), compared the two tools, and used a Decision Tree (F1 68.6%) to find where fraud slips through.

# CONTEXT
A card issuer promoting itself as one of the safest needed to catch fraud. The brief asked for a comparison of visualisation tools on a real analytical problem.

# MY ROLE
Classifier, both dashboards, ChatGPT experiment, analysis and report.

# WHAT I DID
• Engineered cardholder age at transaction time and charted fraud by category, state, hour, weekday and amount
• Compared Perceptron, K-nearest neighbours, SVM and Decision Tree on an 80/20 split, judged on precision, recall, F1 and run time, since accuracy reaches 99.66% by default at this imbalance
• Exported the 107 missed frauds to a second dashboard view to see what the model misses
• Built a two-tab Shiny app (bslib, ggplot2, dplyr, lubridate) and a Tableau dashboard with map and tooltips
• Tested ChatGPT as a prototyper, then proposed five flagging rules for a hybrid rules plus ML approach

# RESULTS
• Decision Tree: 249 frauds caught, 107 missed, 121 false alarms on 67,921 test transactions (precision 67.3%, recall 69.9%)
• Five categories hold 71 of the 107 misses: shopping in-store, miscellaneous online, online shopping, food and dining, travel
• Tableau was more convenient on clean data, Shiny suits heavier preprocessing, and ChatGPT gave starting templates, not finished apps

# TECH STACK
Python, scikit-learn, R, Shiny, ggplot2, Tableau, ChatGPT
