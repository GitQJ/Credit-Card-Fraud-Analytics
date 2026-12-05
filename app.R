###################
# Import Libraries
###################

# install.packages('shiny')
library(shiny)
# install.packages('bslib')
library(bslib)
# install.packages('ggplot2')
library(ggplot2)
# install.packages('dplyr')
library(dplyr)
# install.packages('lubridate')
library(lubridate)
# install.packages('formattable')
library(formattable)

###################
# Read data in R
###################

data <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/credit_card_fraud.csv")
FN.data <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/fn_df.csv")
ML.data <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/ml_df.csv")

###################
# Whole data
###################

# Preprocessing data
data$is_fraud <- factor(data$is_fraud, labels = c('Legit','Fraudulent') )
data$merchant <- factor(data$merchant)
data$category <- factor(data$category)
data$city <- factor(data$city)
data$state <- factor(data$state)
data$job <- factor(data$job)

# Computing Fraud Percentages
fraud.percentages <- data %>%
  count(is_fraud) %>%
  mutate(ratio = n /sum(n))
fraud.percentages

nb.fraud <- fraud.percentages %>%
  filter(is_fraud =='Fraudulent') %>%
  pull(n)
nb.fraud

perc.fraud <- fraud.percentages %>%
  filter(is_fraud =='Fraudulent') %>%
  pull(ratio)
round(perc.fraud,3)

# Computing hour of the day, age at time of transaction and weekday
data$hour <- factor(hour(data$trans_date_trans_time),levels = seq(0,23),ordered = TRUE)
data$trans_date_trans_time <- as_date(as_datetime(data$trans_date_trans_time))
data$dob <- as_date(as_datetime(data$dob))
date.diff <- difftime(data$trans_date_trans_time, data$dob, units = "days") / 365
data$age_at_transaction <- as.numeric(paste(round(date.diff,0)))
data$weekday <- factor(weekdays(data$trans_date_trans_time),levels = c("Monday",
                                                                       "Tuesday",
                                                                       "Wednesday",
                                                                       "Thursday",
                                                                       "Friday",
                                                                       "Saturday",
                                                                       "Sunday"),
                       ordered = TRUE)

# Filter Fradulent Transactions
is_fraud.data <- data %>%
  filter(is_fraud =='Fraudulent')

# Top 5 fraudulent merchant categories
fraud.cat.data <- is_fraud.data %>%
  group_by(category) %>%
  count(is_fraud) %>%
  arrange(desc(n)) %>%
  head(5)

###################
# ML data
###################

# Assigning metrics
True.negatives <- ML.data$True.Negatives
False.negatives <- ML.data$False.Negatives
False.positives <- ML.data$False.Positives
True.positives <- ML.data$True.Positives
Accuracy <- ML.data$Accuracy
Precision <- ML.data$Precision
Recall <- ML.data$Recall
F1 <- ML.data$F1.Score
Performance <- ML.data$Performance.time

###################
# FN data
###################

# Top 5 fraudulent merchant categories
FN.cat.data <- FN.data %>%
  group_by(category) %>%
  count(is_fraud) %>%
  arrange(desc(n)) %>%
  head(5)

################################################################################
# Define UI for Dashboard app ----
ui <- page_sidebar(
  
  # App title ----
  title = "Credit Card Fraud Analytics",
  theme = bs_theme(preset = "minty",font_scale = 1.5,heading_font = "Helvetica Neue",base_font = "Helvetica Neue"),
  
  # Sidebar panel for inputs ----
  sidebar = sidebar(
    
    # Input: Selector for variable to plot against category ----
    selectInput(
      "category",
      "Choose the Merchant Category:",
      c(
        "All" = "All",
        "Grocery (POS)" = "grocery_pos",
        "Entertainment" = "entertainment",
        "Shopping (POS)" = "shopping_pos",
        "Miscellaneous (POS)" = "misc_pos",
        "Shopping (Online)" = "shopping_net",
        "Gas/Transport" = "gas_transport",
        "Miscellaneous (Online)" = "misc_net",
        "Grocery (Online)" = "grocery_net",
        "Food & Dining" = "food_dining",
        "Health & Fitness" = "health_fitness",
        "Kids & Pets" = "kids_pets",
        "Home" = "home",
        "Personal Care" = "personal_care",
        "Travel" = "travel"
      )
    ),
    # Text description on the sidebard
    tags$h3("Overview"),
    tags$body("This dashboard provides Market KPis and visuals to understand
              the Credit Card Fraud Transactions, provided by Datacamp.
              We also run a Decision Tree ML Algorithm to understand if the model
              is suitable and which rules we could set to predict the maximum of Fraudulent
              Transactions "),
    tags$h3("Instructions"),
    tags$body("The top-right corner buttons helps you navigate between Market and
              ML Analysis. Simply on their respective buttons"),
    tags$body("The merchant category button above allows to filter visuals based on categories."),
  ),
  
  # Navigation set with 2 panels
  navset_card_underline(
    title = "Market & Machine Learning Analysis",
    # Panel with Market Analytics ----
    nav_panel("Market",page_fillable(
      # Adding cards to develop the layout
      layout_columns(
        card(card_header("Total Fraudulent Transactions"),textOutput('Fraud.tr'),max_height="125px"),
        card(card_header("Fraudulent Transaction %"),textOutput('Fraud.prec'),max_height="125px"),
        card(card_header("Total Fraudulent Amount"),textOutput('Fraud.amt'),max_height="125px"),
        card(card_header("Top 5 Fraudulent Merchant Categories"),plotOutput("Top5"))
      ),

    layout_columns(card(card_header("Age At Transaction"),plotOutput("BoxPlot")),
                   
                   card(card_header("Time Series"),
                        card(card_header("Weekday Breakdown"),plotOutput("Weekday")),
                        card(card_header("Hour Breakdown"),plotOutput("Hour"))),
                   
                   card(card_header("Fraud Amount Histogram"),plotOutput("Histogram"))
    ),         
    ),
  ),
    
    # Panel with ML analytics ----
    nav_panel("Machine Learning",
              page_fillable(
                # Adding cards to develop the layout
                layout_columns(
                  card(card_header("Accuracy"),textOutput('Accuracy'),max_height="125px"),
                  card(card_header("Precision"),textOutput('Precision'),max_height="125px"),
                  card(card_header("Recall"),textOutput('Recall'),max_height="125px"),
                  card(card_header("Performance"),textOutput('Performance'),max_height="125px"),
                  card(card_header("F1 Score"),textOutput('F1'),max_height="125px")
                ),
                card(card_header("Confusion Matrix"),
                     layout_columns(card(card_header("True Negatives"),textOutput('True.negatives'),style="color:green",max_height="125px"),card(card_header("False Positives"),textOutput('False.positives'),style="color:red",max_height="125px")),
                     layout_columns(card(card_header("False Negatives"),textOutput('False.negatives'),style="color:red",max_height="125px"),card(card_header("True Positives"),textOutput('True.positives'),style="color:green",max_height="125px"))),
                card(card_header("False Negative Amounts Histogram"),plotOutput("FN.Amounts"),max_height="225px"),
                card(card_header("False Negative Top 5 Fraudulent Merchant Categories"),plotOutput("FN.categories"),max_height="225px")
              ),)
  )
)

################################################################################
# Define server logic to plot various variables against mpg ----
server <- function(input, output) {
  # Render Number of Fraudulent Transaction
  output$Fraud.tr<-renderText({paste(comma(fraud.percentages[2,2],digits = 0L))})
  
  # Render Percentage of Fraudulent Transaction
  output$Fraud.prec<-renderText({paste(round(fraud.percentages[2,3] * 100,4), "%")})
  
  # # Render Total Fraud Amount
  output$Fraud.amt<-renderText({paste("$",comma(sum(is_fraud.data$amt)))})
  
  # Render Top 5 Fraudulent Merchant Categories
  output$Top5 <- renderPlot({
    ggplot(fraud.cat.data,aes(x=n,y=reorder(category,n))) + geom_bar(stat="identity", color='lightblue',fill='lightblue') + 
      labs(x="Number of Fraudulent Transactions",y="Merchant Category")
  })
  
  # Render Age at transaction time boxplots
  output$BoxPlot <- renderPlot({
    if (input$category!= "All") {
      ggplot(data = data %>% filter(category==input$category), aes(x=is_fraud,y = age_at_transaction)) +
        geom_boxplot(fill='aquamarine2') + 
        labs(x="Transaction type",y="Age of Cardholder")
    } else{
      ggplot(data = data, aes(x=is_fraud,y = age_at_transaction)) +
        geom_boxplot(fill='aquamarine2') + 
        labs(x="Transaction type",y="Age of Cardholder")
    }
  })
  
  # Render Weekday breakdown time series
  output$Weekday <- renderPlot({
    if (input$category!= "All") {
    ggplot(is_fraud.data%>% filter(category==input$category),(aes(x=weekday,fill=is_fraud))) + geom_bar() +guides(fill = FALSE) + 
        labs(x="Day of the week",y="Number of Fraudulent Transactions")
    } else{
      ggplot(is_fraud.data,(aes(x=weekday,fill=is_fraud))) + geom_bar() + guides(fill = FALSE) + 
        labs(x="Day of the week",y="Number of Fraudulent Transactions")
    }
  })
  
  # Render Hourly breakdown time series
  output$Hour <- renderPlot({
    if (input$category!= "All") {
    ggplot(is_fraud.data%>% filter(category==input$category),(aes(x=hour,fill=is_fraud))) + geom_bar() + guides(fill = FALSE) + 
        labs(x="Hour of the day",y="Number of Fraudulent Transactions")
    } else{
      ggplot(is_fraud.data,(aes(x=hour,fill=is_fraud))) + geom_bar() + guides(fill = FALSE) + 
        labs(x="Hour of the day",y="Number of Fraudulent Transactions")
    }
  })
  
  # Render Fraudulent amounts histogram
  output$Histogram <- renderPlot({
    if (input$category!= "All") {
    ggplot(data = is_fraud.data%>% filter(category==input$category), aes(x =amt)) + geom_histogram(color='darkorange',fill='darkorange')+ 
        labs(x="Fraudulent Transactions amounts",y="Frequencies")
    } else{
      ggplot(data = is_fraud.data, aes(x =amt)) + geom_histogram(color='darkorange',fill='darkorange')+ 
        labs(x="Fraudulent Transactions amounts",y="Frequencies")
    }
  })
  
  ###########
  #ML
  ##############
  
  # Render Accuracy metric
  output$Accuracy<-renderText({paste(round(Accuracy * 100,2),"%")})
  
  # Rended Precision metric
  output$Precision<-renderText({paste(round(Precision * 100,2),"%")})
  
  # Render Recall metric
  output$Recall<-renderText({paste(round(Recall * 100,2),"%")})
  
  # Render Performance metric
  output$Performance<-renderText({paste(round(Performance,2),"secs")})
  
  # Render F1-Score metric
  output$F1<-renderText({paste(round(F1 * 100,2),"%")})
  
  # Render Fraudulent amounts histogram
  output$FN.Amounts <- renderPlot({
    if (input$category!= "All") {
      ggplot(data = FN.data%>% filter(category==input$category), aes(x =amt)) + geom_histogram(color='darkorange',fill='darkorange')+ 
        labs(x="Fraudulent Transactions amounts",y="Frequencies")
    } else{
      ggplot(data = FN.data, aes(x =amt)) + geom_histogram(color='darkorange',fill='darkorange')+ 
        labs(x="Fraudulent Transactions amounts",y="Frequencies")
    }
  })
  
  # Render Top 5 Fraudulent Merchant categories
  output$FN.categories <- renderPlot({
    ggplot(FN.cat.data,aes(x=n,y=reorder(category,n))) + geom_bar(stat="identity", color='lightblue',fill='lightblue') + 
    labs(x="Number of Fraudulent Transactions",y="Merchant Categories")
  })


# Render True Negatives
  output$True.negatives<-renderText({True.negatives})

# Render False Negatives
  output$False.negatives<-renderText({False.negatives})

# Render False Positives
  output$False.positives<-renderText({False.positives})

# Render True positives
  output$True.positives<-renderText({True.positives})
}
################################################################################
# Run the application 
shinyApp(ui = ui, server = server)
