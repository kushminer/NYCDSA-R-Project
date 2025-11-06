################################################################################
#                           DATA CLEANING & PREPROCESSING                      #
################################################################################
#
# Purpose: Clean and prepare raw A/B testing data for analysis
#
# This script performs the following operations:
# 1. Loads raw CSV data for both bidding strategies
# 2. Standardizes column names and data types
# 3. Handles missing values
# 4. Creates derived variables (weekday)
# 5. Transforms data from wide to long format for analysis
#
# Data Sources:
#   - control_group.csv: Average Bidding strategy data
#   - test_group.csv: Maximum Bidding strategy data
#
################################################################################

# Load Required Libraries
library(tidyr)      # Data tidying and reshaping
library(purrr)      # Functional programming tools
library(broom)      # Tidy statistical outputs
library(dplyr)      # Data manipulation
library(scales)     # Scaling functions for plots
library(plotly)     # Interactive visualizations
library(nortest)    # Normality tests (Anderson-Darling)
library(ggplot2)    # Static visualizations
library(forcats)    # Factor manipulation
library(reshape2)   # Data reshaping (melt/cast)
library(gridExtra)  # Arranging multiple plots


################################################################################
#                              LOAD RAW DATA                                   #
################################################################################

# Load control group data (Average Bidding strategy)
# File uses semicolon delimiter and has headers in first data row
average_bidding <- read.csv("control_group.csv",
                            sep = ";",      # Semicolon-delimited file
                            header = FALSE) # No header row, will add manually

# Load test group data (Maximum Bidding strategy)
maximum_bidding <- read.csv("test_group.csv",
                            sep = ";",      # Semicolon-delimited file
                            header = FALSE) # No header row, will add manually


################################################################################
#                           DATA STANDARDIZATION                               #
################################################################################

# Define standardized column names for both datasets
column_names <- c("Campaign Name",   # Name of the advertising campaign
                  "Date",            # Date of observation (format: DD.MM.YYYY)
                  "Spend (USD)",     # Advertising spend in US dollars
                  "Impressions",     # Number of ad views
                  "Reach",           # Unique users who saw the ad
                  "Website Clicks",  # Clicks on the ad leading to website
                  "Searches",        # Number of searches conducted
                  "View Content",    # Users who viewed product content
                  "Add to Cart",     # Items added to shopping cart
                  "Purchase")        # Completed purchases

# Apply column names to both datasets
colnames(maximum_bidding) <- column_names
colnames(average_bidding) <- column_names

# Remove the first row which contains original header labels
average_bidding <- average_bidding[-1,]
maximum_bidding <- maximum_bidding[-1,]

# Convert numeric columns from character to integer type
numeric_cols <- c("Spend (USD)", "Impressions", "Reach", "Website Clicks",
                  "Searches", "View Content", "Add to Cart", "Purchase")
average_bidding[, numeric_cols] <- sapply(average_bidding[, numeric_cols], as.integer)
maximum_bidding[, numeric_cols] <- sapply(maximum_bidding[, numeric_cols], as.integer)

# Convert date column from character to Date type (format: DD.MM.YYYY)
average_bidding$Date <- as.Date(average_bidding$Date, "%d.%m.%Y")
maximum_bidding$Date <- as.Date(maximum_bidding$Date, "%d.%m.%Y")


################################################################################
#                          MISSING VALUE HANDLING                              #
################################################################################

# Initial check for missing values in average_bidding
# Returns row and column indices of missing/empty values
which(is.na(average_bidding) | average_bidding == "", arr.ind = TRUE)
sum(is.na(average_bidding))  # Count total missing values

# Check for missing values in maximum_bidding
which(is.na(maximum_bidding) | maximum_bidding == "", arr.ind = TRUE)
sum(is.na(maximum_bidding))  # Count total missing values

# Remove row 5 (date: 8/5/2019) which has 7 missing values
# Decision: Remove same row from both groups to maintain temporal balance
# This ensures both groups cover the exact same time period
average_bidding <- average_bidding[-5, ] # Has 7 missing values
maximum_bidding <- maximum_bidding[-5, ] # Removed for data balance

# Verify missing values have been successfully removed
which(is.na(average_bidding) | average_bidding == "", arr.ind = TRUE)
sum(is.na(average_bidding))
which(is.na(maximum_bidding) | maximum_bidding == "", arr.ind = TRUE)
sum(is.na(maximum_bidding))

# Reset row indices to sequential numbering after row removal
rownames(average_bidding) <- 1:nrow(average_bidding)
rownames(maximum_bidding) <- 1:nrow(maximum_bidding)


################################################################################
#                          FEATURE ENGINEERING                                 #
################################################################################

# Add weekday column for potential day-of-week analysis
average_bidding$Weekday <- weekdays(average_bidding$Date)
maximum_bidding$Weekday <- weekdays(maximum_bidding$Date)

################################################################################
#                    DATA TRANSFORMATION (WIDE TO LONG FORMAT)                 #
################################################################################
#
# Transform data from wide format to long format for easier analysis and plotting
# Wide format: Each metric is a separate column
# Long format: All metrics stacked with 'variable' and 'value' columns
#
# This transformation facilitates:
# - Group comparisons across multiple metrics
# - Faceted visualizations
# - Statistical analysis pipelines

# Define metrics to transform into long format
columns_to_melt <- c("Spend (USD)",     # Total advertising spend
                     "Impressions",     # Ad impressions
                     "Reach",           # Unique reach
                     "Website Clicks",  # Click-through
                     "Searches",        # Search activity
                     "View Content",    # Content views
                     "Add to Cart",     # Cart additions
                     "Purchase")        # Completed purchases

# Melt average bidding data: Date is identifier, metrics are measured values
average_bidding_melt <- melt(average_bidding,
                             id.vars = "Date",
                             measure.vars = columns_to_melt)

# Melt maximum bidding data using same structure
maximum_bidding_melt <- melt(maximum_bidding,
                             id.vars = "Date",
                             measure.vars = columns_to_melt)

# Add group identifier column to distinguish between bidding strategies
average_bidding_melt$group <- "average_bidding"
maximum_bidding_melt$group <- "maximum_bidding"

# Combine both datasets into single data frame for comparative analysis
combined_data <- rbind(average_bidding_melt, maximum_bidding_melt)

# Add weekday information for temporal pattern analysis
combined_data$Weekday <- weekdays(combined_data$Date)

# Rename group values to display-friendly format
combined_data$group <- gsub("average_bidding", "Average Bidding",
                            gsub("maximum_bidding", "Maximum Bidding", combined_data$group))


################################################################################
#                          DATA CLEANING COMPLETE                              #
################################################################################
#
# Output: combined_data dataframe
#
# Structure:
#   - Date: Date of observation
#   - variable: Metric name (Impressions, Clicks, Purchases, etc.)
#   - value: Metric value for that date
#   - group: Bidding strategy (Average Bidding or Maximum Bidding)
#   - Weekday: Day of the week
#
# This clean dataset is now ready for:
#   - Statistical analysis (hypothesis testing)
#   - Visualization (time series, comparisons)
#   - Metric calculations (conversion rates, costs)
#
################################################################################


