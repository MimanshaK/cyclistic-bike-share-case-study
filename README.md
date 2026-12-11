# Cyclistic Bike-Share Case Study
### A Comparative Analysis of Casual Riders and Annual Members

## 1. Project Overview

This project analyses bike-share usage patterns to understand how casual riders and annual members use Cyclistic differently.

The objective is to identify meaningful differences in rider behaviour and explore how these insights could inform strategies to encourage casual riders to become annual members.

Cyclistic is the fictional bike-share company used in the original Google Data Analytics case study. The underlying trip records are sourced from Divvy.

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
- Retained rides exceeding 24 hours (4,056 casual and 1,072 member rides); the median is reported alongside the average to limit their influence.
- Preserved records with missing station information rather than removing them from the entire dataset.

The standard SQL analysis uses `trips_valid`, filtered to the reporting period of November 1, 2025, through October 31, 2026.

The Power BI dashboard uses the deduplicated `trips_cleaned` table. Therefore, its underlying source population differs slightly from the reporting-period-filtered SQL analytical population.

## 4. Tools and Technologies

| Tool | Application |
|---|---|
| Google BigQuery | Data validation, cleaning, consolidation and SQL analysis |
| SQL | Exploratory data analysis and business metric calculations |
| Microsoft Power BI | Interactive dashboard development and visualisation |
| Visual Studio Code | SQL script documentation and project organisation |

## 5. Exploratory Data Analysis

The SQL analysis explores ten areas to identify differences in usage patterns between casual riders and annual members:

1. Overall rider composition
2. Monthly ride volume and rider share
3. Weekday versus weekend behaviour
4. Hourly usage patterns
5. Ride duration comparison
6. Bike-type preferences
7. Popular starting stations
8. Popular ending stations
9. Ride distance analysis
10. Same-station versus different-station rides

The analysis uses aggregate metrics, percentage distributions, average and median ride durations, geographic station comparisons and straight-line distance estimates.

## 6. Key Business Findings

The analysis identified five important differences between casual riders and annual members.

### 1. Rider Composition

Annual members account for the majority of recorded rides.

- Annual members: 4,054,930 rides (64.42%)
- Casual riders: 2,239,329 rides (35.58%)
- Total: 6,294,259 rides

Casual riders represent a substantial share of overall riding activity and provide an opportunity for further membership-conversion experiments.

### 2. Weekly Riding Patterns

Casual riders demonstrate a stronger concentration of weekend activity.

- 36.64% of casual rides occur on Saturdays and Sundays.
- 23.30% of member rides occur on Saturdays and Sundays.
- Saturday is the most popular day for casual riders.
- Tuesday is the most popular day for annual members.

### 3. Ride Duration

Casual riders record longer average ride durations than annual members.

| Rider Category | Average Duration | Median Duration |
|---|---:|---:|
| Casual | 20.12 minutes | 10.7 minutes |
| Annual Members | 12.26 minutes | 8.5 minutes |

Casual riders recorded longer average ride durations in all 12 months of the reporting period.

### 4. Bike-Type Preferences

Electric bikes account for a larger proportion of casual rides.

| Rider Category | Electric Bikes | Classic Bikes |
|---|---:|---:|
| Casual | 76.06% | 23.94% |
| Annual Members | 69.84% | 30.16% |

Casual riders have a 6.22 percentage-point higher electric-bike share than annual members.

### 5. Monthly and Geographical Patterns

Casual rider activity varies considerably across the reporting period.

- July 2026 recorded the highest casual-rider share at 41.17%.
- January 2026 recorded the lowest casual-rider share at 17.96%.
- Annual members remained the majority in every month.

Geographical analysis also identified differences in frequently used stations.

Casual riders' popular starting stations include Navy Pier, Millennium Park, Shedd Aquarium and other prominent waterfront or landmark locations.

Annual members' popular starting stations include Canal St & Madison St, State St & Chicago Ave and other downtown intersections.

These patterns highlight opportunities to investigate location-specific and time-specific membership campaigns.

## 7. Business Recommendations

Based on the observed differences in rider behaviour, three marketing experiments are proposed.

### 1. Test Weekend Membership Campaigns

Casual riders demonstrate a stronger concentration of weekend activity than annual members.

Cyclistic could test targeted membership promotions during weekends to evaluate whether these periods provide effective opportunities to encourage membership purchases.

### 2. Explore Location-Based Membership Promotions

Popular casual-rider starting stations include waterfront and landmark locations such as Navy Pier and Millennium Park.

Cyclistic could test targeted membership messaging at locations with substantial casual-rider activity and measure engagement and conversion.

### 3. Test Ride-Pattern-Based Membership Messaging

Casual riders record longer average ride durations than annual members across all 12 months.

Cyclistic could test messaging that highlights the potential value of annual membership for riders with recurring or longer-duration usage patterns.

**Important:** These recommendations are proposed experiments based on observed usage patterns, not proven conversion strategies. Their effectiveness would need to be evaluated using membership, campaign engagement and conversion data.

## 8. Power BI Dashboard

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

## 9. Analytical Considerations

- The reporting period covers rides with `DATE(started_at)` between November 1, 2025, and October 31, 2026.
- Timestamps are interpreted as local Chicago time, consistent with the observed 08:00 and 17:00 activity peaks and the 29 invalid-duration records occurring during the November 2, 2025 Chicago daylight-saving fallback. No timezone conversion is applied in the SQL analysis.
- The unit of analysis is an individual ride; the dataset does not provide unique customer identifiers.
- Straight-line distance estimates are based on the recorded start and end coordinates and do not represent actual cycling route distances.
- Ride-duration averages and medians are interpreted with consideration for unusually long rides.
- Some analyses use smaller populations because they require additional conditions, such as valid coordinates or non-null station information.

## 10. Limitations
- The dataset does not contain trip-purpose information.
- Unique rider identities are unavailable, so individual repeat behaviour cannot be reliably tracked.
- The analysis cannot establish why a rider chooses casual or annual membership.
- Actual membership conversions, campaign engagement, revenue impact and retention cannot be measured using trip records alone.
- One year of data is insufficient to establish recurring seasonal patterns.
- Evaluating proposed marketing initiatives would require additional membership and campaign-level data.

## 11. Project Structure

```text
Cyclistic-Bike-Share-Case-Study/
│
├── documentation/
│   └── Cyclistic_Project_Documentation.pdf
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

## 12. Conclusion

This project demonstrates how SQL and Power BI can be used to transform large-scale operational data into meaningful business insights.

The analysis identifies measurable differences in riding behaviour between casual riders and annual members, particularly in weekend activity, ride duration, bike-type preferences and geographical usage patterns.

These findings provide a foundation for developing and testing targeted membership-conversion strategies.

The proposed initiatives would require further evaluation using campaign engagement, membership and conversion data to establish their effectiveness.

## Full Project Documentation

For a detailed walkthrough of the project methodology, data validation,
cleaning, SQL analysis, exploratory findings and recommendations:

[View Full Project Documentation (PDF)](documentation/Cyclistic_Project_Documentation.pdf)

---

**Project:** Cyclistic Bike-Share Case Study  
**Reporting Period:** November 2025 – October 2026  
**Tools:** Google BigQuery | SQL | Microsoft Power BI | Visual Studio Code