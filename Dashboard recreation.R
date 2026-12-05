# install.packages("shiny")
# install.packages("shinydashboard")
# install.packages("leaflet")
# install.packages("ggplot2")
# install.packages("dplyr")
# install.packages("DT")
# install.packages("lubridate")

# Load necessary libraries
library(shiny)
library(shinydashboard)
library(leaflet)
library(ggplot2)
library(dplyr)
library(DT)
library(lubridate)

# Load data
data <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/credit_card_fraud.csv")

# Load ML metrics dataframe
ml_df <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/ml_df.csv")

# Prepare data
fraud_transactions <- filter(data, is_fraud == 1)

fraud_transactions$trans_date_trans_time <- ymd_hms(fraud_transactions$trans_date_trans_time)  # Convert to POSIXct
fraud_transactions$hour_of_day <- hour(fraud_transactions$trans_date_trans_time)  # Extract hour

# Define UI
ui <- dashboardPage(
  dashboardHeader(title = "Credit Card Fraud Analytics"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Dashboard", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("Additional Analysis", tabName = "analysis", icon = icon("line-chart"))
    )
  ),
  dashboardBody(
    tabItems(
      # First tab content
      tabItem(tabName = "dashboard",
              fluidRow(
                box(title = "Map of Fraudulent Transactions", status = "primary", solidHeader = TRUE, 
                    leafletOutput("map", height = 450)),
                box(title = "Fraudulent Transactions Overview", status = "warning", solidHeader = TRUE, 
                    dataTableOutput("fraudTable"))
              ),
              fluidRow(
                box(title = "Fraudulent Transactions by Hour", status = "info", plotOutput("hourlyPlot")),
                box(title = "Total Fraudulent Transactions", status = "danger", textOutput("totalFraud"))
              )
      ),
      # Second tab content
      tabItem(tabName = "analysis",
              fluidRow(
                box(title = "ML Algorithm Metrics", status = "primary", solidHeader = TRUE,
                    dataTableOutput("mlMetrics"))
              ),
              
      )
    )
  )
)

# Define server logic
server <- function(input, output) {
  output$map <- renderLeaflet({
    leaflet(data = fraud_transactions) %>%
      addTiles() %>%
      addCircles(lng = ~long, lat = ~lat, weight = 1, radius = ~amt)
  })
  
  output$fraudTable <- renderDataTable({
    DT::datatable(fraud_transactions)
  })
  
  output$hourlyPlot <- renderPlot({
    ggplot(fraud_transactions, aes(x = hour_of_day, fill = category)) +
      geom_histogram(stat = "count", binwidth = 1) +
      theme_minimal() +
      labs(title = "Hourly Distribution of Fraudulent Transactions", x = "Hour", y = "Count")
  })
  
  output$totalFraud <- renderText({
    paste("Total Fraudulent Transactions: ", nrow(fraud_transactions))
  })
  
  # Output for ML Metrics
  output$mlMetrics <- renderDataTable({
    DT::datatable(ml_df, options = list(pageLength = nrow(ml_df), searching = FALSE, lengthChange = FALSE))
  })
}

# Run the application 
shinyApp(ui = ui, server = server)
