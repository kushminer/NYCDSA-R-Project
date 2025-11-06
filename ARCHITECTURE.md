# Project Architecture

This document provides a detailed overview of the project structure, data flow, and component relationships for the Google Ads A/B Testing Dashboard.

## Table of Contents

1. [Project Overview](#project-overview)
2. [File Structure](#file-structure)
3. [Data Flow](#data-flow)
4. [Component Dependencies](#component-dependencies)
5. [Key Functions](#key-functions)
6. [Statistical Methods](#statistical-methods)

## Project Overview

This project is a Shiny web application that provides interactive analysis and visualization of A/B testing results for Google Ads bidding strategies. The application follows a modular architecture with clear separation between data processing, analysis, and presentation layers.

### Technology Stack

- **Backend**: R (version 4.x+)
- **Web Framework**: Shiny, shinydashboard
- **Data Processing**: dplyr, tidyr, reshape2
- **Visualization**: ggplot2 (static), Plotly (interactive)
- **Statistical Analysis**: stats (base), nortest, broom

## File Structure

```
NYCDSA-R-Project/
│
├── README.md                    # Project documentation
├── ARCHITECTURE.md              # This file - technical architecture
├── LICENSE                      # MIT License
├── .gitignore                   # Git ignore patterns
│
├── Data Files
│   ├── control_group.csv        # Average Bidding data (test group)
│   └── test_group.csv           # Maximum Bidding data (control group)
│
├── Shiny Application
│   ├── server.R                 # Server-side logic and reactive outputs
│   └── ui.R                     # User interface definition
│
├── Data Processing
│   └── data_cleaning.R          # Data loading, cleaning, transformation
│
├── Analysis Modules
│   ├── conversion_metrics.R     # Conversion rate calculations & plots
│   ├── key_metrics.R            # Key metrics calculations & plots
│   ├── cost_metrics.R           # Cost analysis calculations & plots
│   └── normality_check.R        # Statistical normality testing
│
├── Deployment
│   └── rsconnect/               # Shinyapps.io deployment configuration
│
└── Archive
    └── catch_all_prev_work/     # Previous analysis iterations
```

## Data Flow

### 1. Data Loading & Cleaning (`data_cleaning.R`)

```
Raw CSV Files (control_group.csv, test_group.csv)
        │
        ├─> Read CSVs with semicolon delimiter
        ├─> Standardize column names
        ├─> Convert data types (character → integer, Date)
        ├─> Handle missing values (remove row 5 from both groups)
        ├─> Add derived features (Weekday)
        └─> Transform to long format
                │
                └─> combined_data (primary data frame)
```

**Output**: `combined_data` - Long format data frame with columns:
- `Date`: Observation date
- `variable`: Metric name (Impressions, Clicks, etc.)
- `value`: Metric value
- `group`: Bidding strategy (Average Bidding / Maximum Bidding)
- `Weekday`: Day of the week

### 2. Analysis Modules

Each analysis module sources `data_cleaning.R` and performs specific calculations:

#### Conversion Metrics (`conversion_metrics.R`)
```
combined_data
    │
    ├─> Calculate conversion rates
    │   ├─> CTR_R = Website Clicks / Impressions
    │   ├─> PR_R = Purchases / Impressions
    │   └─> PR_ATC = Purchases / Add to Cart
    │
    ├─> Perform hypothesis testing (Wilcoxon)
    ├─> Run Monte Carlo simulations (10,000 iterations)
    └─> Generate visualizations
```

**Outputs**:
- `conversion_rate_per_var` - Daily conversion rates
- `conversion_rate_dataframe` - Summary statistics table
- `plot_conversion_metrics_daily()` - Plotly visualization function
- `plot_cumulative_conversion_metrics()` - Win probability plots

#### Key Metrics (`key_metrics.R`)
```
combined_data
    │
    ├─> Filter for key variables (Impressions, Clicks, Purchases)
    ├─> Calculate summary statistics
    ├─> Perform hypothesis testing (Wilcoxon)
    └─> Generate visualizations
```

**Outputs**:
- `key_metrics` - Summary statistics table
- `plot_key_metrics_daily()` - Plotly visualization function
- `plot_cumulative_key_metrics()` - Cumulative trend plots

#### Cost Metrics (`cost_metrics.R`)
```
combined_data
    │
    ├─> Calculate cost per action metrics
    │   ├─> CPI = Spend / Impressions
    │   ├─> CPC = Spend / Website Clicks
    │   └─> CPP = Spend / Purchases
    │
    ├─> Perform hypothesis testing (Wilcoxon)
    ├─> Run Monte Carlo simulations (10,000 iterations)
    └─> Generate visualizations
```

**Outputs**:
- `daily_cost_metrics` - Daily cost calculations
- `wide_total_cost_metrics` - Summary statistics table
- `daily_cost_metrics_plot()` - Plotly visualization function
- `plot_cumulative_cost_metrics()` - Win probability plots

### 3. Shiny Application

#### Server Logic (`server.R`)
```
UI Input (user selections)
        │
        ├─> Conversion Metrics Tab
        │   ├─> input$conversion_metric → renderPlotly()
        │   ├─> → renderPlot() (cumulative)
        │   └─> → renderTable() (statistics)
        │
        ├─> Key Metrics Tab
        │   ├─> input$raw_metric → renderPlotly()
        │   ├─> → renderPlot() (cumulative)
        │   └─> → renderTable() (statistics)
        │
        └─> Cost Metrics Tab
            ├─> input$cost_metric → renderPlotly()
            ├─> → renderPlot() (cumulative)
            └─> → renderTable() (statistics)
```

#### UI Definition (`ui.R`)
```
dashboardPage
    │
    ├─> dashboardHeader (title)
    │
    ├─> dashboardSidebar (navigation menu)
    │   ├─> Test Introduction
    │   ├─> Conversion Metrics
    │   ├─> Key Metrics
    │   └─> Cost Metrics
    │
    └─> dashboardBody (tab content)
        ├─> Test Introduction Tab (static content)
        ├─> Conversion Metrics Tab (interactive)
        ├─> Key Metrics Tab (interactive)
        └─> Cost Metrics Tab (interactive)
```

## Component Dependencies

### Dependency Graph

```
server.R
    │
    ├── ui.R
    ├── conversion_metrics.R
    │       └── data_cleaning.R
    ├── key_metrics.R
    │       └── data_cleaning.R
    └── cost_metrics.R
            └── data_cleaning.R

normality_check.R
    └── data_cleaning.R (independent, not used in app)
```

### Load Order

1. `data_cleaning.R` - Loaded first by all analysis modules
2. `conversion_metrics.R`, `key_metrics.R`, `cost_metrics.R` - Loaded by server.R
3. `ui.R` - Loaded by server.R
4. `server.R` - Entry point, launches application

## Key Functions

### Data Processing

| Function | Location | Purpose |
|----------|----------|---------|
| N/A (direct operations) | `data_cleaning.R` | Data loading and transformation |

### Visualization Functions

| Function | Location | Returns | Description |
|----------|----------|---------|-------------|
| `plot_conversion_metrics_daily()` | `conversion_metrics.R` | Plotly object | Daily conversion rate time series |
| `plot_cumulative_conversion_metrics()` | `conversion_metrics.R` | ggplot object | Win probability visualization |
| `plot_key_metrics_daily()` | `key_metrics.R` | Plotly object | Daily key metrics time series |
| `plot_cumulative_key_metrics()` | `key_metrics.R` | ggplot object | Cumulative metrics over time |
| `daily_cost_metrics_plot()` | `cost_metrics.R` | Plotly object | Daily cost metrics time series |
| `plot_cumulative_cost_metrics()` | `cost_metrics.R` | ggplot object | Win probability for costs |

### Statistical Functions

| Function | Location | Purpose |
|----------|----------|---------|
| `wilcox.test()` | Base R (used in all metric files) | Non-parametric hypothesis testing |
| `shapiro.test()` | `normality_check.R` | Test for normal distribution |
| `ad.test()` | `normality_check.R` | Anderson-Darling normality test |
| Monte Carlo simulation (custom) | `conversion_metrics.R`, `cost_metrics.R` | Win probability calculation |

## Statistical Methods

### Hypothesis Testing

**Method**: Wilcoxon Rank Sum Test (Mann-Whitney U Test)
- **Type**: Non-parametric
- **Null Hypothesis**: No difference between bidding strategies
- **Significance Level**: α = 0.05
- **Rationale**: Data is not normally distributed (confirmed by normality tests)

### Win Probability Analysis

**Method**: Monte Carlo Simulation
- **Iterations**: 10,000
- **Process**:
  1. Sample with replacement from historical data
  2. Calculate mean for each sample
  3. Compare Average Bidding vs Maximum Bidding
  4. Win probability = proportion where Average Bidding performs better

### Metrics Calculated

#### Conversion Metrics
- **CTR** (Clickthrough Rate): `Website Clicks / Impressions`
- **PR** (Purchase Rate): `Purchases / Impressions`
- **Cart Completion Rate**: `Purchases / Add to Cart`

#### Cost Metrics
- **CPI** (Cost per Impression): `Spend / Impressions`
- **CPC** (Cost per Click): `Spend / Website Clicks`
- **CPP** (Cost per Purchase): `Spend / Purchases`

#### Lift Calculation
```r
Lift = ((Average Bidding Value - Maximum Bidding Value) / Maximum Bidding Value) × 100
```

## Design Patterns

### Modular Architecture
- Each analysis type is encapsulated in its own file
- Shared data processing is centralized in `data_cleaning.R`
- Clear separation between data, logic, and presentation

### Source Dependencies
- All analysis modules source `data_cleaning.R` for consistent data
- `server.R` sources all components needed for the application
- No circular dependencies

### Reactive Programming
- Server uses Shiny's reactive programming model
- User inputs trigger reactive outputs
- Efficient re-rendering only when inputs change

## Performance Considerations

### Data Loading
- CSV files loaded once when application starts
- Data transformations cached in global environment
- No redundant calculations

### Plotting
- Plotly used for interactive plots (user can zoom, pan, hover)
- ggplot2 used for static plots (faster rendering)
- Plot functions accept filtered data to avoid redundant operations

### Statistical Analysis
- Hypothesis tests performed once during module load
- Results cached in data frames
- Monte Carlo simulations pre-calculated (not run on each render)

## Future Enhancements

### Potential Improvements
1. **Dynamic Data Loading**: Connect to Google Ads API for live data
2. **Date Range Filtering**: Allow users to select custom date ranges
3. **Downloadable Reports**: Export analysis as PDF or Excel
4. **Additional Segmentation**: Analyze by day of week, campaign type
5. **Forecasting**: Add time series forecasting models
6. **ROI Calculations**: Include revenue data for ROI/ROAS analysis

### Scalability Considerations
- Current design handles small datasets efficiently
- For larger datasets, consider:
  - Database backend (PostgreSQL, SQLite)
  - Data sampling for visualizations
  - Caching strategy for expensive computations
  - Asynchronous processing for long-running analyses

## Deployment

### Local Development
```r
shiny::runApp()
```

### Production Deployment (Shinyapps.io)
```r
library(rsconnect)
rsconnect::deployApp()
```

Configuration stored in `rsconnect/` directory.

---

**Last Updated**: 2025-11-06
**Maintainer**: NYC Data Science Academy Project
