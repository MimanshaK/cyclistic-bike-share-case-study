/*
=========================================================
CYCLISTIC BIKE-SHARE CASE STUDY
File: 02_data_cleaning.sql
=========================================================

PURPOSE:
Document and perform the data cleaning transformations
on the consolidated Cyclistic trip dataset.

SOURCE:
cyclistic-analytics.cyclistic.trips_master

OUTPUT:
1. trips_cleaned - duplicate ride IDs removed
2. trips_valid   - records with valid timestamps

DATA PERIOD:
November 2025 - October 2026

IMPORTANT:
The CREATE OR REPLACE statements recreate the table
and view if executed. Do not rerun them unnecessarily.

The Power BI dashboard uses trips_cleaned.
The EDA SQL analyses use trips_valid.
*/


-- =======================================================
-- 1. REMOVE DUPLICATE RIDE IDs
-- =======================================================

/*
OBJECTIVE:
Retain one record for each unique ride_id.

METHOD:
- ROW_NUMBER() assigns a sequential number to records
  sharing the same ride_id.
- PARTITION BY ride_id groups duplicate records.
- ORDER BY source_month prioritises the earliest source month.
- WHERE row_num = 1 retains one record per ride.
- EXCEPT(row_num) removes the temporary ranking column.

The original investigation identified 35 excess records.
*/

CREATE OR REPLACE TABLE
  `cyclistic-analytics.cyclistic.trips_cleaned` AS

SELECT * EXCEPT(row_num)
FROM (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY ride_id
      ORDER BY source_month
    ) AS row_num
  FROM
    `cyclistic-analytics.cyclistic.trips_master`
)
WHERE row_num = 1;


-- =======================================================
-- 2. EXCLUDE INVALID TIMESTAMP RECORDS FROM THE EDA VIEW
-- =======================================================

/*
OBJECTIVE:
Create a view containing records with valid timestamps.

FILTERING CONDITIONS:
- started_at must not be NULL.
- ended_at must not be NULL.
- ended_at must be later than started_at.

This excludes records with:
- Missing start timestamps.
- Missing end timestamps.
- Negative-duration rides.
- Zero-duration rides.

The validation results identified 29 records where
the end timestamp was not later than the start timestamp.
No missing start or end timestamps were identified.

Rides exceeding 24 hours are retained for separate
investigation and are not automatically excluded.
*/

CREATE OR REPLACE VIEW
  `cyclistic-analytics.cyclistic.trips_valid` AS

SELECT
  *
FROM
  `cyclistic-analytics.cyclistic.trips_cleaned`
WHERE
  started_at IS NOT NULL
  AND ended_at IS NOT NULL
  AND ended_at > started_at;


-- =======================================================
-- 3. VERIFY RECORD COUNTS ACROSS CLEANING STAGES
-- =======================================================

/*
OBJECTIVE:
Compare record counts before and after cleaning.

This verification checks:
- Original consolidated record count.
- Records remaining after duplicate removal.
- Records remaining after timestamp filtering.
- Number of unique ride IDs in the final EDA view.
*/

SELECT
  (
    SELECT COUNT(*)
    FROM `cyclistic-analytics.cyclistic.trips_master`
  ) AS master_records,

  (
    SELECT COUNT(*)
    FROM `cyclistic-analytics.cyclistic.trips_cleaned`
  ) AS cleaned_records,

  (
    SELECT COUNT(*)
    FROM `cyclistic-analytics.cyclistic.trips_valid`
  ) AS valid_records,

  (
    SELECT COUNT(DISTINCT ride_id)
    FROM `cyclistic-analytics.cyclistic.trips_valid`
  ) AS unique_valid_ride_ids;


-- =======================================================
-- 4. CLEANING RESULTS SUMMARY
-- =======================================================

/*
VERIFIED RESULTS:

Original consolidated records:  6,294,451

Duplicate records removed:             35

Records after deduplication:    6,294,416

Invalid timestamp records excluded:    29

Final valid records:            6,294,387

Unique valid ride IDs:          6,294,387


DATASET USAGE:

trips_master:
Consolidated source dataset.

trips_cleaned:
Deduplicated dataset used as the Power BI data source.
Rides with invalid timestamps remain in this table.

trips_valid:
View excluding records with missing or invalid
timestamps. Used for the SQL exploratory analysis.


VALIDATION FINDINGS:

1. 35 excess records were removed during deduplication.

2. 29 records where the end timestamp was not later
   than the start timestamp were excluded from the
   final analytical view.

3. The final valid record count matches the number
   of distinct ride IDs.

4. No duplicate ride IDs remain in trips_valid.

5. Rides exceeding 24 hours remain in the dataset
   for separate investigation.
*/


-- END OF DATA CLEANING SCRIPT