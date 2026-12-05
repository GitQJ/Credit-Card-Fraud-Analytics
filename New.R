# install.packages("shiny")
# install.packages("dplyr")
# install.packages("ggplot2")
# install.packages("leaflet")

library(shiny)
library(dplyr)
library(ggplot2)
library(leaflet)

# Load and prepare data
df <- read.csv("/Users/Quentin/Desktop/Hdip Data Science and Analytics/Year 1/Semester 3/DATA8008 - Data Visualisation & Analytics/Assignment 2/credit_card_fraud.csv")
df$trans_date_trans_time <- as.POSIXct(df$trans_date_trans_time, format = "%Y-%m-%d %H:%M:%S")  # Adjust format as per your CSV

ui <- fluidPage(
  titlePanel("Credit Card Transactions Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("stateInput", "Select State:", choices = unique(df$state)),
      dateRangeInput("dateInput", "Select Date Range:", start = min(df$trans_date_trans_time), end = max(df$trans_date_trans_time)),
      checkboxGroupInput("fraudInput", "Show:", choices = c("All", "Fraud", "Not Fraud"), selected = "All")
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Map", leafletOutput("map")),
        tabPanel("Transactions", dataTableOutput("table")),
        tabPanel("Summary", plotOutput("plot"))
      )
    )
  )
)

server <- function(input, output) {
  filteredData <- reactive({
    data <- df %>%
      filter(state == input$stateInput,
             trans_date_trans_time >= input$dateInput[1],
             trans_date_trans_time <= input$dateInput[2])
    
    if ("Fraud" %in% input$fraudInput && "Not Fraud" %in% input$fraudInput) {
      data <- data
    } else if ("Fraud" %in% input$fraudInput) {
      data <- data %>% filter(is_fraud == 1)
    } else if ("Not Fraud" %in% input$fraudInput) {
      data <- data %>% filter(is_fraud == 0)
    }
    
    data
  })
  
  output$map <- renderLeaflet({
    data <- filteredData()
    leaflet(data) %>%
      addTiles() %>%
      addCircleMarkers(lng = ~merch_long, lat = ~merch_lat, popup = ~paste("Amount: $", amt))
  })
  
  output$table <- renderDataTable({
    filteredData()
  })
  
  output$plot <- renderPlot({
    data <- filteredData()
    ggplot(data, aes(x = category, fill = factor(is_fraud))) +
      geom_bar(stat = "count", position = "dodge") +
      theme_minimal() +
      labs(fill = "Fraud", x = "Category", y = "Number of Transactions")
  })
}

shinyApp(ui = ui, server = server)
