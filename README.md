# Cyclistic Bike-Share Case Study
### A Comparative Analysis of Casual Riders and Annual Members

## 1. Project Overview

This project analyses bike-share usage patterns to understand how casual riders and annual members use Cyclistic differently.

The objective is to identify meaningful differences in rider behaviour and explore how these insights could inform strategies to encourage casual riders to become annual members.

Cyclistic is the fictional bike-share company used in the case study. The underlying trip records are sourced from Divvy.

The project combines SQL-based analysis in Google BigQuery with interactive data visualisation in Microsoft Power BI.

## 2. Business Question

**How do annual members and casual riders use Cyclistic bikes differently, and how can those differences inform strategies to convert casual riders into annual members?**

## 3. Dataset

- **Data source:** Divvy trip data
- **Reporting period:** November 2025 – October 2026
- **Source files:** 12 monthly datasets
- **Original consolidated records:** 6,294,451
- **Records after deduplication:** 6,294,416
- **Records in the valid analytical view:** 6,294,387

Each record represents an individual ride. The dataset includes ride IDs, bike types, rider categories, start and end timestamps, and station information.

### Data Preparation

The 12 monthly source files were consolidated, validated and prepared for analysis.

| Dataset | Records | Purpose |
|---|---:|---|
| `trips_master` | 6,294,451 | Consolidated source data |
| `trips_cleaned` | 6,294,416 | Deduplicated dataset; Power BI source |
| `trips_valid` | 6,294,387 | View excluding missing or invalid timestamps; SQL analysis source |

Key data preparation decisions:

- Removed 35 excess records associated with duplicate ride IDs.
- Excluded 29 records where the end timestamp was not later than the start timestamp from the analytical view.
- Retained rides exceeding 24 hours for separate investigation.
- Preserved records with missing station information rather than removing them from the entire dataset.

## 4. Tools and Technologies

| Tool | Application |
|---|---|
| Google BigQuery | Data validation, cleaning, consolidation and SQL analysis |
| SQL | Exploratory data analysis and business metric calculations |
| Microsoft Power BI | Interactive dashboard development and visualisation |
| Visual Studio Code | SQL script documentation and project organisation |

## 5. Exploratory Data Analysis

The SQL analysis examines eight areas:

1. Overall rider distribution
2. Monthly ride patterns
3. Weekday and weekend behaviour
4. Hourly usage patterns
5. Ride duration
6. Bike-type preferences
7. Popular starting stations
8. Popular ending stations

Additional geographic and distance-related analysis supports the dashboard's exploration of rider behaviour.

## 6. Power BI Dashboard

The interactive dashboard contains four pages:

1. Executive Overview
2. Rider Behavior
3. Geographical Insights
4. Findings & Actions

Interactive filters allow exploration by month, rider type and bike type.

### Dashboard Previews

#### 01. Executive Overview

![Executive Overview](visuals/01_executive_overview.png)

Provides an overview of rider composition and differences in weekly, monthly and hourly usage patterns.

#### 02. Rider Behavior

![Rider Behavior](visuals/02_rider_behavior.png)

Explores ride duration, bike-type preferences, same-station versus different-station rides, and straight-line distance distribution.

#### 03. Geographical Insights

![Geographical Insights](visuals/03_geographical_insights.png)

Compares the ten most frequently used starting stations for casual riders and annual members.

#### 04. Findings & Actions

![Findings & Actions](visuals/04_findings_actions.png)

Communicates the key behavioural findings and proposed marketing experiments.

## 7. Analytical Considerations

- The reporting period covers rides with stored UTC start dates from November 2025 through October 2026.
- Chicago local time (`America/Chicago`) is used for weekday and hourly classification.
- The unit of analysis is an individual ride; the dataset does not provide unique customer identifiers.
- Straight-line distance estimates are based on station coordinates and do not represent actual travel distance.
- Ride-duration averages and medians are interpreted with consideration for unusually long rides.

## 8. Limitations

- The dataset does not contain trip-purpose information.
- Unique rider identities are unavailable, so individual repeat behaviour cannot be reliably tracked.
- The analysis cannot establish why a rider chooses casual or annual membership.
- Actual membership conversions, campaign engagement, revenue impact and retention cannot be measured using trip records alone.
- Evaluating proposed marketing initiatives would require additional membership and campaign-level data.

## 9. Business Implications

The analysis informs three proposed marketing experiments presented in the dashboard's Findings & Actions page.

These initiatives are hypotheses for further testing, not proven conversion strategies. Their effectiveness would need to be evaluated using membership, campaign engagement and conversion data.

## 10. Project Structure

```text
Cyclistic-Bike-Share-Case-Study/
│
├── scripts/
│   ├── 01_data_validation.sql
│   ├── 02_data_cleaning.sql
│   └── 03_exploratory_data_analysis.sql
│
├── visuals/
│   ├── 01_executive_overview.png
│   ├── 02_rider_behavior.png
│   ├── 03_geographical_insights.png
│   └── 04_findings_actions.png
│
├── .gitignore
└── README.md
```

Original source CSV files, processed data and the Power BI working file are retained locally and excluded from version control.

---

**Project:** Cyclistic Bike-Share Case Study  
**Reporting Period:** November 2025 – October 2026  
**Tools:** Google BigQuery | SQL | Microsoft Power BI | Visual Studio Code