/*
=========================================================
CYCLISTIC BIKE-SHARE CASE STUDY
File: 03_exploratory_data_analysis.sql
=========================================================

PURPOSE:
Explore differences in usage patterns between
annual members and casual riders.

CENTRAL BUSINESS QUESTION:
How do annual members and casual riders use
Cyclistic bikes differently?

DATA SOURCE:
cyclistic-analytics.cyclistic.trips_valid

REPORTING PERIOD:
November 2025 - October 2026

IMPORTANT:
All analyses use the same reporting period.
The reporting-period filter uses stored UTC dates.
Chicago local time (America/Chicago) is used
for weekday/weekend and hourly classification.
The original cleaned dataset is not modified.
*/


-- =======================================================
-- EDA 01. OVERALL RIDER DISTRIBUTION
-- =======================================================

/*
BUSINESS QUESTION:
What proportion of total rides comes from annual
members versus casual riders?

METRICS:
1. Total rides by rider category
2. Percentage of total rides
*/

SELECT
    member_casual AS rider_type,
    COUNT(*) AS total_rides,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS ride_percentage

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

GROUP BY
    member_casual

ORDER BY
    total_rides DESC;


-- =======================================================
-- EDA 02. MONTHLY RIDER USAGE PATTERNS
-- =======================================================

/*
BUSINESS QUESTION:
How does monthly ride volume differ between
annual members and casual riders?

OBJECTIVE:
Identify monthly usage patterns and potential
seasonal differences.

METRIC:
Total rides per month by rider category.
*/

SELECT
    FORMAT_DATE('%Y-%m', DATE(started_at)) AS ride_month,
    member_casual AS rider_type,
    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

GROUP BY
    ride_month,
    rider_type

ORDER BY
    ride_month,
    rider_type;


-- =======================================================
-- EDA 03. WEEKDAY VS WEEKEND RIDER BEHAVIOUR
-- =======================================================

/*
BUSINESS QUESTION:
How does riding activity differ between weekdays
and weekends for annual members and casual riders?

OBJECTIVE:
Compare ride volumes and average daily usage.

DAY CLASSIFICATION:
Monday - Friday: Weekday
Saturday - Sunday: Weekend

ADDITIONAL METRICS:
1. Total rides
2. Number of active ride days
3. Average rides per active day
4. Percentage of rides within each rider category

TIMEZONE:
Chicago local time (America/Chicago).
*/

WITH daily_summary AS (

    SELECT
        member_casual AS rider_type,

        CASE
            WHEN EXTRACT(
                DAYOFWEEK FROM started_at AT TIME ZONE 'America/Chicago'
            ) IN (1, 7)
                THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,

        COUNT(*) AS total_rides,

        COUNT(DISTINCT DATE(started_at, 'America/Chicago'))
            AS active_ride_days

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN
        DATE '2025-11-01' AND DATE '2026-10-31'

    GROUP BY
        rider_type,
        day_type
)

SELECT
    rider_type,
    day_type,
    total_rides,
    active_ride_days,

    ROUND(
        total_rides * 1.0 / active_ride_days,
        2
    ) AS average_rides_per_active_day,

    ROUND(
        total_rides * 100.0 /
        SUM(total_rides) OVER (
            PARTITION BY rider_type
        ),
        2
    ) AS rider_category_percentage

FROM
    daily_summary

ORDER BY
    rider_type,
    day_type;


-- =======================================================
-- EDA 04. HOURLY RIDER USAGE PATTERNS
-- =======================================================

/*
BUSINESS QUESTION:
At what times of the day do annual members
and casual riders use Cyclistic bikes?

OBJECTIVE:
Identify hourly usage patterns and peak hours.

METRICS:
1. Rider category
2. Hour of ride start
3. Total rides per hour

TIMEZONE:
Chicago local time (America/Chicago).
Timezone conversion was previously tested
during exploratory analysis.
*/

SELECT
    member_casual AS rider_type,

    EXTRACT(
        HOUR FROM started_at AT TIME ZONE 'America/Chicago'
    ) AS ride_hour,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

GROUP BY
    rider_type,
    ride_hour

ORDER BY
    rider_type,
    ride_hour;


-- =======================================================
-- EDA 05. RIDE DURATION ANALYSIS
-- =======================================================

/*
BUSINESS QUESTION:
How does ride duration differ between annual members
and casual riders?

OBJECTIVE:
Compare ride duration across rider categories.

METRICS:
1. Total rides
2. Average ride duration
3. Median ride duration
4. Rides exceeding 24 hours

DURATION UNIT:
Minutes

NOTE:
Long-duration rides are retained in the dataset.
Their effect on average duration should be considered.
*/

SELECT
    member_casual AS rider_type,

    COUNT(*) AS total_rides,

    ROUND(
        AVG(
            TIMESTAMP_DIFF(ended_at, started_at, SECOND)
        ) / 60.0,
        2
    ) AS avg_ride_duration_minutes,

    ROUND(
        APPROX_QUANTILES(
            TIMESTAMP_DIFF(ended_at, started_at, SECOND) / 60.0,
            100
        )[OFFSET(50)],
        2
    ) AS median_ride_duration_minutes,

    COUNTIF(
        TIMESTAMP_DIFF(ended_at, started_at, SECOND) > 86400
    ) AS rides_over_24_hours

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

GROUP BY
    rider_type

ORDER BY
    avg_ride_duration_minutes DESC;


-- =======================================================
-- EDA 06. BIKE-TYPE PREFERENCES
-- =======================================================

/*
BUSINESS QUESTION:
Do annual members and casual riders show different
preferences for bike types?

OBJECTIVE:
Compare bike-type usage within each rider category.

METRICS:
1. Total rides by rider category
2. Total rides by bike type
3. Bike-type percentage within each rider category
*/

SELECT
    member_casual AS rider_type,
    rideable_type AS bike_type,

    COUNT(*) AS total_rides,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY member_casual
        ),
        2
    ) AS bike_type_percentage

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

GROUP BY
    member_casual,
    rideable_type

ORDER BY
    rider_type,
    total_rides DESC;


-- =======================================================
-- EDA 07. POPULAR STARTING STATIONS
-- =======================================================

/*
BUSINESS QUESTION:
Which starting stations are most frequently used
by annual members and casual riders?

OBJECTIVE:
Identify the top 10 starting stations for each
rider category.

NOTE:
Records with missing or blank station names
are excluded from this analysis.
*/

SELECT
    member_casual AS rider_type,

    TRIM(start_station_name) AS station_name,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

    AND start_station_name IS NOT NULL
    AND TRIM(start_station_name) != ''

GROUP BY
    member_casual,
    station_name

QUALIFY
    ROW_NUMBER() OVER (
        PARTITION BY member_casual
        ORDER BY
            COUNT(*) DESC,
            station_name ASC
    ) <= 10

ORDER BY
    rider_type,
    total_rides DESC,
    station_name ASC;


-- =======================================================
-- EDA 08. POPULAR ENDING STATIONS
-- =======================================================

/*
BUSINESS QUESTION:
Which ending stations are most frequently used
by annual members and casual riders?

OBJECTIVE:
Identify the top 10 ending stations for each
rider category.

NOTE:
Records with missing or blank station names
are excluded from this analysis.
*/

SELECT
    member_casual AS rider_type,

    TRIM(end_station_name) AS station_name,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN
    DATE '2025-11-01' AND DATE '2026-10-31'

    AND end_station_name IS NOT NULL
    AND TRIM(end_station_name) != ''

GROUP BY
    member_casual,
    station_name

QUALIFY
    ROW_NUMBER() OVER (
        PARTITION BY member_casual
        ORDER BY
            COUNT(*) DESC,
            station_name ASC
    ) <= 10

ORDER BY
    rider_type,
    total_rides DESC,
    station_name ASC;


-- END OF EXPLORATORY DATA ANALYSIS SCRIPT