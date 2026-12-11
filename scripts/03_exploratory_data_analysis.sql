/*
=============================================================
CYCLISTIC BIKE-SHARE CASE STUDY
File: 03_exploratory_data_analysis.sql
=============================================================

PURPOSE
Explore differences in usage patterns between annual
members and casual riders.

CENTRAL BUSINESS QUESTION
How do annual members and casual riders use Cyclistic
bikes differently?

DATA SOURCE
`cyclistic-analytics.cyclistic.trips_valid`

REPORTING PERIOD
November 1, 2025 - October 31, 2026

REPORTING PERIOD FILTER
Based on DATE(started_at), with timestamps interpreted
as local Chicago time for this analysis.

TIME INTERPRETATION

Timestamps are treated as local Chicago time, consistent
with the observed 08:00 and 17:00 activity peaks and the
29 invalid-duration records occurring during the November
2, 2025 Chicago daylight-saving fallback.

No timezone conversion is applied in this analysis.

DATA NOTES
1. trips_valid contains 6,294,387 records.
2. 35 duplicate ride IDs were removed when creating
   trips_cleaned.
3. 29 records with ended_at <= started_at are excluded
   from trips_valid. These records occur on November 2,
   2025, during the Chicago daylight-saving fallback.
   Their original time sequence cannot be reliably reconstructed
   without explicit UTC offset fields in the source timestamps.
4. Rides exceeding 24 hours are retained.
5. Missing station information is retained in the main
   dataset. Station analyses exclude records without
   the station information required for that analysis.
6. Distance is calculated as straight-line distance between
   recorded start and end coordinates, not actual route distance.

IMPORTANT
This script contains SELECT queries only.
It does not modify or recreate any existing tables or views.

=============================================================
*/


-- ==========================================================
-- EDA 01. OVERALL RIDER COMPOSITION
-- ==========================================================

/*
BUSINESS QUESTION:
What proportion of total rides comes from annual members
versus casual riders?

METRICS:
- Total rides by rider category
- Percentage of total rides

NOTE:
Ride counts represent trips, not unique customers.
*/

SELECT
    member_casual AS rider_type,
    COUNT(*) AS total_rides,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS ride_percentage

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

GROUP BY
    member_casual

ORDER BY
    total_rides DESC;


-- ==========================================================
-- EDA 02. MONTHLY RIDE VOLUME AND RIDER SHARE
-- ==========================================================

/*
BUSINESS QUESTION:
How does monthly ride volume differ between annual members
and casual riders?

OBJECTIVE:
Compare monthly ride counts and each rider category's
share of total rides within that month.

METRICS:
- Monthly ride volume
- Monthly percentage share by rider category

INTERPRETATION:
Monthly share is calculated against the total rides
recorded in the same month.
*/

WITH monthly_rides AS (

    SELECT
        DATE_TRUNC(DATE(started_at), MONTH) AS ride_month,
        member_casual AS rider_type,
        COUNT(*) AS total_rides

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN DATE '2025-11-01'
                             AND DATE '2026-10-31'

    GROUP BY
        ride_month,
        rider_type
)

SELECT
    FORMAT_DATE('%Y-%m', ride_month) AS ride_month,
    rider_type,
    total_rides,

    ROUND(
        total_rides * 100.0 /
        SUM(total_rides) OVER (
            PARTITION BY ride_month
        ),
        2
    ) AS monthly_ride_percentage

FROM
    monthly_rides

ORDER BY
    ride_month,
    rider_type;


-- ==========================================================
-- EDA 03. WEEKDAY VS WEEKEND RIDER BEHAVIOUR
-- ==========================================================

/*
BUSINESS QUESTION:
How does riding activity differ between weekdays and
weekends for annual members and casual riders?

DAY CLASSIFICATION:
- Monday to Friday: Weekday
- Saturday and Sunday: Weekend

METRICS:
- Total rides
- Number of calendar days
- Average rides per day
- Percentage of rides within each rider category

TIME HANDLING:
Day classification uses started_at, interpreted as
local Chicago time for this analysis.
No timezone conversion is applied.
*/

WITH daily_summary AS (

    SELECT
        member_casual AS rider_type,

        CASE
            WHEN EXTRACT(DAYOFWEEK FROM started_at) IN (1, 7)
                THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,

        COUNT(*) AS total_rides,

        COUNT(DISTINCT DATE(started_at)) AS number_of_days

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN DATE '2025-11-01'
                             AND DATE '2026-10-31'

    GROUP BY
        rider_type,
        day_type
)

SELECT
    rider_type,
    day_type,
    total_rides,
    number_of_days,

    ROUND(
        total_rides * 1.0 / number_of_days,
        2
    ) AS average_rides_per_day,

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


-- ==========================================================
-- EDA 04. HOURLY RIDER USAGE PATTERNS
-- ==========================================================

/*
BUSINESS QUESTION:
At what hours of the day do annual members and casual
riders start their rides?

OBJECTIVE:
Identify hourly usage patterns and peak hours.

METRICS:
- Rider category
- Hour of ride start
- Total rides

TIME HANDLING:
Hour is extracted from started_at, interpreted as
local Chicago time for this analysis.
No timezone conversion is applied.
*/

SELECT
    member_casual AS rider_type,

    EXTRACT(HOUR FROM started_at) AS ride_hour,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

GROUP BY
    rider_type,
    ride_hour

ORDER BY
    rider_type,
    ride_hour;


-- ==========================================================
-- EDA 05. RIDE DURATION ANALYSIS
-- ==========================================================

/*
BUSINESS QUESTION:
How does ride duration differ between annual members
and casual riders?

METRICS:
- Total rides
- Average ride duration
- Median ride duration
- Number of rides exceeding 24 hours

DURATION UNIT:
Minutes

IMPORTANT:
Rides exceeding 24 hours are retained in this analysis.
They can influence the average, so the median is also
reported as a measure less affected by unusually long rides.

The 29 records excluded from trips_valid are not included.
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
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

GROUP BY
    rider_type

ORDER BY
    avg_ride_duration_minutes DESC;


-- ==========================================================
-- EDA 06. BIKE-TYPE PREFERENCES
-- ==========================================================

/*
BUSINESS QUESTION:
Do annual members and casual riders show different
preferences for bike types?

OBJECTIVE:
Compare bike-type usage within each rider category.

METRICS:
- Total rides by rider category
- Total rides by bike type
- Bike-type percentage within each rider category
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
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

GROUP BY
    member_casual,
    rideable_type

ORDER BY
    rider_type,
    total_rides DESC;


-- ==========================================================
-- EDA 07. POPULAR STARTING STATIONS
-- ==========================================================

/*
BUSINESS QUESTION:
Which starting stations are most frequently used by
annual members and casual riders?

OBJECTIVE:
Identify the top 10 starting stations for each rider category.

DATA HANDLING:
Records with missing or blank starting station names
are excluded from this station-level analysis.

RANKING:
ROW_NUMBER ranks stations by ride count.
Station name is used as a secondary sort for consistent
tie handling.
*/

SELECT
    member_casual AS rider_type,

    TRIM(start_station_name) AS station_name,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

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


-- ==========================================================
-- EDA 08. POPULAR ENDING STATIONS
-- ==========================================================

/*
BUSINESS QUESTION:
Which ending stations are most frequently used by
annual members and casual riders?

OBJECTIVE:
Identify the top 10 ending stations for each rider category.

DATA HANDLING:
Records with missing or blank ending station names
are excluded from this station-level analysis.

RANKING:
ROW_NUMBER ranks stations by ride count.
Station name is used as a secondary sort for consistent
tie handling.
*/

SELECT
    member_casual AS rider_type,

    TRIM(end_station_name) AS station_name,

    COUNT(*) AS total_rides

FROM
    `cyclistic-analytics.cyclistic.trips_valid`

WHERE
    DATE(started_at) BETWEEN DATE '2025-11-01'
                         AND DATE '2026-10-31'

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


-- ==========================================================
-- EDA 09. RIDE DISTANCE ANALYSIS
-- ==========================================================

/*
BUSINESS QUESTION:
How does the estimated distance of rides differ between
annual members and casual riders?

OBJECTIVE:
Compare average straight-line distance and the distribution
of rides across distance categories.

DISTANCE CALCULATION:
ST_DISTANCE calculates the straight-line distance between
start and end coordinates.

DISTANCE UNIT:
Kilometres

DATA HANDLING:
Only records with:
- Positive ride duration
- Non-null start and end coordinates
- Latitude values between -90 and 90
- Longitude values between -180 and 180

are included.

IMPORTANT:
Straight-line distance is not the actual cycling route
distance. It is an estimate based on recorded coordinates.
*/


-- 09A. AVERAGE STRAIGHT-LINE DISTANCE BY RIDER CATEGORY

WITH ride_distances AS (

    SELECT
        member_casual AS rider_type,

        ST_DISTANCE(
            ST_GEOGPOINT(start_lng, start_lat),
            ST_GEOGPOINT(end_lng, end_lat)
        ) / 1000 AS distance_km

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN DATE '2025-11-01'
                             AND DATE '2026-10-31'

        AND ended_at > started_at

        AND start_lat IS NOT NULL
        AND start_lng IS NOT NULL
        AND end_lat IS NOT NULL
        AND end_lng IS NOT NULL

        AND start_lat BETWEEN -90 AND 90
        AND end_lat BETWEEN -90 AND 90
        AND start_lng BETWEEN -180 AND 180
        AND end_lng BETWEEN -180 AND 180
)

SELECT
    rider_type,

    COUNT(*) AS rides_with_valid_coordinates,

    ROUND(
        AVG(distance_km),
        2
    ) AS average_straight_line_distance_km

FROM
    ride_distances

GROUP BY
    rider_type

ORDER BY
    average_straight_line_distance_km DESC;


-- 09B. RIDE DISTANCE CATEGORY DISTRIBUTION

/*
Distance categories:
- 0 to 1 km
- 1 to 3 km
- 3 to 5 km
- More than 5 km

Percentages are calculated within each rider category.
*/

WITH ride_distances AS (

    SELECT
        member_casual AS rider_type,

        ST_DISTANCE(
            ST_GEOGPOINT(start_lng, start_lat),
            ST_GEOGPOINT(end_lng, end_lat)
        ) / 1000 AS distance_km

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN DATE '2025-11-01'
                             AND DATE '2026-10-31'

        AND ended_at > started_at

        AND start_lat IS NOT NULL
        AND start_lng IS NOT NULL
        AND end_lat IS NOT NULL
        AND end_lng IS NOT NULL

        AND start_lat BETWEEN -90 AND 90
        AND end_lat BETWEEN -90 AND 90
        AND start_lng BETWEEN -180 AND 180
        AND end_lng BETWEEN -180 AND 180
),

distance_categories AS (

    SELECT
        rider_type,

        CASE
            WHEN distance_km <= 1 THEN '0-1 km'
            WHEN distance_km <= 3 THEN '1-3 km'
            WHEN distance_km <= 5 THEN '3-5 km'
            ELSE 'More than 5 km'
        END AS distance_category

    FROM
        ride_distances
)

SELECT
    rider_type,
    distance_category,

    COUNT(*) AS total_rides,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY rider_type
        ),
        2
    ) AS rider_category_percentage

FROM
    distance_categories

GROUP BY
    rider_type,
    distance_category

ORDER BY
    rider_type,
    CASE distance_category
        WHEN '0-1 km' THEN 1
        WHEN '1-3 km' THEN 2
        WHEN '3-5 km' THEN 3
        WHEN 'More than 5 km' THEN 4
    END;


-- ==========================================================
-- EDA 10. SAME-STATION VS DIFFERENT-STATION RIDES
-- ==========================================================

/*
BUSINESS QUESTION:
How frequently do rides start and end at the same station
compared with rides that end at a different station?

OBJECTIVE:
Compare same-station and different-station rides
between rider categories.

CLASSIFICATION:
- Same station: start_station_id = end_station_id
- Different stations: start_station_id != end_station_id

DATA HANDLING:
Only rides with both start_station_id and end_station_id
available are included.

DENOMINATOR:
Percentages are calculated from rides with both station IDs.
Rides with missing station IDs are excluded from this
specific comparison, not from the main dataset.

IMPORTANT:
A same-station ride does not establish the purpose of
the journey.
*/

WITH station_comparison AS (

    SELECT
        member_casual AS rider_type,

        CASE
            WHEN start_station_id = end_station_id
                THEN 'Same station'
            ELSE 'Different stations'
        END AS ride_type,

        COUNT(*) AS total_rides

    FROM
        `cyclistic-analytics.cyclistic.trips_valid`

    WHERE
        DATE(started_at) BETWEEN DATE '2025-11-01'
                             AND DATE '2026-10-31'

        AND start_station_id IS NOT NULL
        AND TRIM(start_station_id) != ''

        AND end_station_id IS NOT NULL
        AND TRIM(end_station_id) != ''

    GROUP BY
        rider_type,
        ride_type
)

SELECT
    rider_type,
    ride_type,
    total_rides,

    ROUND(
        total_rides * 100.0 /
        SUM(total_rides) OVER (
            PARTITION BY rider_type
        ),
        2
    ) AS rider_category_percentage

FROM
    station_comparison

ORDER BY
    rider_type,
    ride_type;


-- ==========================================================
-- END OF EXPLORATORY DATA ANALYSIS SCRIPT
-- ==========================================================