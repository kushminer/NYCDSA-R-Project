################################################################################
#                        SHINY SERVER LOGIC                                    #
################################################################################
#
# Purpose: Define reactive server-side logic for A/B Testing Dashboard
#
# This server handles:
# - Rendering interactive Plotly charts
# - Rendering static ggplot2 visualizations
# - Displaying data tables
# - Responding to user input selections
#
# Data flows:
# 1. User selects metric from dropdown (input$metric_name)
# 2. Server filters/processes data based on selection
# 3. Visualization functions generate plots
# 4. Output is rendered to UI
#
################################################################################

# Load Required Libraries
library(plotly)     # Interactive visualizations
library(shiny)      # Shiny framework
library(ggplot2)    # Static visualizations
library(rsconnect)  # Deployment to shinyapps.io

# Source UI definition and analysis scripts
source("ui.R")                    # User interface definition
source("cost_metrics.R")          # Cost analysis functions and data
source("key_metrics.R")           # Key metrics functions and data
source("conversion_metrics.R")    # Conversion rate functions and data

################################################################################
#                        SERVER FUNCTION DEFINITION                            #
################################################################################

# Define server logic
# input: User inputs from UI (dropdown selections, etc.)
# output: Rendered outputs to display in UI (plots, tables)
server <- function(input, output) {

  ################################################################################
  #                        CONVERSION METRICS OUTPUTS                            #
  ################################################################################
  # Conversion metrics include: CTR, Purchase Rate, Cart Completion Rate

  # Render daily conversion metrics as interactive Plotly chart
  # Input: User-selected conversion metric (CTR_R, PR_R, PR_ATC)
  # Output: Time series plot comparing Average vs Maximum Bidding
  output$daily_conversion_metrics_plot <- renderPlotly({
    if (length(input$conversion_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    selected_var <- input$conversion_metric
    plot_conversion_metrics_daily(conversion_rate_per_var, selected_var)
  })

  # Render cumulative conversion metrics as static ggplot
  # Shows win probability analysis via Monte Carlo simulation
  output$cumulative_conversion_metrics <- renderPlot({
    if (length(input$conversion_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    daily_kpis <- input$conversion_metric
    plot_cumulative_conversion_metrics(combined_data, daily_kpis)
  })

  # Render conversion metrics summary table
  # Displays lift, p-values, and win probabilities
  output$conversion_metrics_table <- renderTable({
    conversion_rate_dataframe
  }, rownames = FALSE)


  ################################################################################
  #                          KEY METRICS OUTPUTS                                 #
  ################################################################################
  # Key metrics include: Impressions, Website Clicks, Purchases

  # Render daily key metrics as interactive Plotly chart
  # Input: User-selected key metric (Impressions, Website Clicks, Purchase)
  # Output: Time series plot comparing both bidding strategies
  output$daily_key_metrics_plot <- renderPlotly({
    if (length(input$raw_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    include_daily_vars <- input$raw_metric
    plot_key_metrics_daily(combined_data, include_daily_vars)
  })

  # Render cumulative key metrics as static ggplot
  # Shows cumulative totals over the test period
  output$cumulative_key_metrics_plot <- renderPlot({
    if (length(input$raw_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    include_daily_vars <- input$raw_metric
    plot_cumulative_key_metrics(combined_data, include_daily_vars)
  })

  # Render key metrics summary table
  # Displays totals, lift, and p-values
  output$key_metrics_table <- renderTable({
    key_metrics
  }, rownames = FALSE)


  ################################################################################
  #                           COST METRICS OUTPUTS                               #
  ################################################################################
  # Cost metrics include: Spend, CPC, CPI, Cost per Purchase

  # Render daily cost metrics as interactive Plotly chart
  # Input: User-selected cost metric (Spend, CPP, CPI, CPC)
  # Output: Time series plot comparing cost efficiency
  output$daily_cost_metrics_plot <- renderPlotly({
    if (length(input$cost_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    selected_cost_metric <- input$cost_metric
    daily_cost_metrics_plot(daily_cost_metrics, selected_cost_metric)
  })

  # Render cumulative cost metrics as static ggplot
  # Shows win probability for cost efficiency metrics
  output$cumulative_cost_plot <- renderPlot({
    if (length(input$cost_metric) == 0) {
      return(NULL)  # Return nothing if no selection
    }
    selected_cost_metric <- input$cost_metric
    plot_cumulative_cost_metrics(cumulative_cost_metrics, selected_cost_metric)
  })

  # Render cost metrics summary table
  # Displays spend totals, costs, lift, p-values, and win probabilities
  output$cost_metrics_table <- renderTable({
    wide_total_cost_metrics
  }, rownames = FALSE)

}

################################################################################
#                           RUN SHINY APPLICATION                              #
################################################################################

# Launch the Shiny application with defined UI and server
shiny::shinyApp(ui = ui, server = server)

