/*
-- ==========================================================
Cyclistic Bike-Share Case Study
File: 01_data_validation.sql
-- ==========================================================

Purpose:
Validate the consolidated trip records before cleaning.

Period:
November 2025 - October 2026

Validation checks:
1. Total records and distinct ride IDs
2. Missing values
3. Duplicate ride IDs
4. Timestamp validity
5. Ride duration validity
6. Coordinate validity
7. Rider and bike categories
8. Monthly record distribution
9. Monthly schema consistency

Source:
cyclistic-analytics.cyclistic.trips_master
*/

-- ==========================================================
-- 1. Total records and distinct ride IDs
-- ==========================================================
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT ride_id) AS unique_ride_ids,
    COUNT(*) - COUNT(DISTINCT ride_id) AS duplicate_records
FROM `cyclistic-analytics.cyclistic.trips_master`;

-- ==========================================================
-- 2. Missing values
-- ==========================================================

SELECT
    COUNTIF(ride_id IS NULL OR TRIM(ride_id) = '') AS missing_ride_id,
    COUNTIF(rideable_type IS NULL OR TRIM(rideable_type) = '') AS missing_bike_type,
    COUNTIF(started_at IS NULL) AS missing_start_time,
    COUNTIF(ended_at IS NULL) AS missing_end_time,
    COUNTIF(start_station_name IS NULL OR TRIM(start_station_name) = '') AS missing_start_station,
    COUNTIF(end_station_name IS NULL OR TRIM(end_station_name) = '') AS missing_end_station,
    COUNTIF(member_casual IS NULL OR TRIM(member_casual) = '') AS missing_rider_type
FROM `cyclistic-analytics.cyclistic.trips_master`;


-- ==========================================================
-- 3. Duplicate ride IDs
-- ==========================================================

SELECT
    ride_id,
    COUNT(*) AS occurrence_count
FROM `cyclistic-analytics.cyclistic.trips_master`
GROUP BY ride_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;


-- ==========================================================
-- 4. Timestamp validity
-- ==========================================================

SELECT
    COUNTIF(started_at IS NULL) AS missing_start_time,
    COUNTIF(ended_at IS NULL) AS missing_end_time,
    COUNTIF(ended_at < started_at) AS negative_duration,
    COUNTIF(ended_at = started_at) AS zero_duration,
    COUNTIF(ended_at > started_at) AS positive_duration
FROM `cyclistic-analytics.cyclistic.trips_master`;


-- ==========================================================
-- 5. Ride duration validity
-- ==========================================================

SELECT
    COUNT(*) AS total_records,
    COUNTIF(
        ended_at > started_at
        AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) > 1440
    ) AS rides_over_24_hours
FROM `cyclistic-analytics.cyclistic.trips_master`;


-- ==========================================================
-- 6. Coordinate validity
-- ==========================================================

SELECT
    COUNTIF(start_lat IS NULL OR start_lng IS NULL) AS missing_start_coordinates,
    COUNTIF(end_lat IS NULL OR end_lng IS NULL) AS missing_end_coordinates,
    COUNTIF(start_lat NOT BETWEEN -90 AND 90) AS invalid_start_latitude,
    COUNTIF(end_lat NOT BETWEEN -90 AND 90) AS invalid_end_latitude,
    COUNTIF(start_lng NOT BETWEEN -180 AND 180) AS invalid_start_longitude,
    COUNTIF(end_lng NOT BETWEEN -180 AND 180) AS invalid_end_longitude
FROM `cyclistic-analytics.cyclistic.trips_master`;


-- ==========================================================
-- 7. Rider and bike categories
-- ==========================================================

SELECT
    member_casual,
    rideable_type,
    COUNT(*) AS total_rides
FROM `cyclistic-analytics.cyclistic.trips_master`
GROUP BY member_casual, rideable_type
ORDER BY member_casual, total_rides DESC;


-- ==========================================================
-- 8. Monthly record distribution
-- ==========================================================

SELECT
    source_month,
    COUNT(*) AS total_rides
FROM `cyclistic-analytics.cyclistic.trips_master`
GROUP BY source_month
ORDER BY source_month;


-- ==========================================================
-- 9. Monthly schema consistency
-- ==========================================================

SELECT
    table_name,
    COUNT(*) AS column_count,
    STRING_AGG(
        CONCAT(column_name, ' ', data_type),
        ', ' ORDER BY ordinal_position
    ) AS schema_definition
FROM `cyclistic-analytics.cyclistic.INFORMATION_SCHEMA.COLUMNS`
WHERE REGEXP_CONTAINS(
    table_name,
    r'^trips_20[0-9]{2}_[0-9]{2}$'
)
GROUP BY table_name
ORDER BY table_name;

-- END OF DATA VALIDATION SCRIPT