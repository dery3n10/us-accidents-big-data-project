-- U.S. Accidents Project
-- Hive analysis queries
-- Database: us_accidents_project
-- Table: us_accidents_sample
--
-- IMPORTANT:
-- Run these statements individually in Beeline.
-- Wait for each query to finish before running the next one.
-- running the external-table statement.

CREATE DATABASE IF NOT EXISTS us_accidents_project;

USE us_accidents_project;

SELECT current_database();

SHOW TABLES;

-- ============================================================
-- 1. CREATE AND VERIFY THE EXTERNAL TABLE
-- ============================================================

CREATE EXTERNAL TABLE IF NOT EXISTS us_accidents_sample (
    id STRING,
    source STRING,
    severity STRING,
    start_time STRING,
    end_time STRING,
    start_lat STRING,
    start_lng STRING,
    end_lat STRING,
    end_lng STRING,
    distance_mi STRING,
    description STRING,
    street STRING,
    city STRING,
    county STRING,
    state STRING,
    zipcode STRING,
    country STRING,
    timezone STRING,
    airport_code STRING,
    weather_timestamp STRING,
    temperature_f STRING,
    wind_chill_f STRING,
    humidity_pct STRING,
    pressure_in STRING,
    visibility_mi STRING,
    wind_direction STRING,
    wind_speed_mph STRING,
    precipitation_in STRING,
    weather_condition STRING,
    amenity STRING,
    bump STRING,
    crossing STRING,
    give_way STRING,
    junction STRING,
    no_exit STRING,
    railway STRING,
    roundabout STRING,
    station STRING,
    stop STRING,
    traffic_calming STRING,
    traffic_signal STRING,
    turning_loop STRING,
    sunrise_sunset STRING,
    civil_twilight STRING,
    nautical_twilight STRING,
    astronomical_twilight STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
    "separatorChar" = ",",
    "quoteChar" = "\"",
    "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '/user/YOUR_USERNAME/project/us_accidents/sample'
TBLPROPERTIES ('skip.header.line.count' = '1');

DESCRIBE us_accidents_sample;

-- ============================================================
-- 2. PREVIEW AND VERIFY THE DATA
-- ============================================================

-- Preview five accident records.
SELECT
    id,
    severity,
    start_time,
    city,
    state,
    start_lat,
    start_lng
FROM us_accidents_project.us_accidents_sample
LIMIT 5;

-- Verify the number of sample records.
SELECT
    COUNT(*) AS sample_record_count
FROM us_accidents_project.us_accidents_sample;

-- ============================================================
-- 3. ACCIDENTS BY YEAR
-- ============================================================

SELECT
    SUBSTR(start_time, 1, 4) AS accident_year,
    COUNT(*) AS accident_count
FROM us_accidents_project.us_accidents_sample
WHERE start_time IS NOT NULL
  AND start_time != ''
GROUP BY SUBSTR(start_time, 1, 4)
ORDER BY accident_year;

-- ============================================================
-- 4. TOP 10 STATES BY ACCIDENT COUNT
-- ============================================================

SELECT
    state,
    COUNT(*) AS accident_count
FROM us_accidents_project.us_accidents_sample
WHERE state IS NOT NULL
  AND state != ''
GROUP BY state
ORDER BY accident_count DESC
LIMIT 10;

-- ============================================================
-- 5. ACCIDENTS BY SEVERITY LEVEL
-- ============================================================

SELECT
    severity,
    COUNT(*) AS accident_count
FROM us_accidents_project.us_accidents_sample
WHERE severity IN ('1', '2', '3', '4')
GROUP BY severity
ORDER BY severity;

-- ============================================================
-- 6. TOP 10 WEATHER CONDITIONS
-- ============================================================

SELECT
    weather_condition,
    COUNT(*) AS accident_count
FROM us_accidents_project.us_accidents_sample
WHERE weather_condition IS NOT NULL
  AND weather_condition != ''
GROUP BY weather_condition
ORDER BY accident_count DESC
LIMIT 10;

-- ============================================================
-- 7. ACCIDENTS BY HOUR OF DAY
-- ============================================================

SELECT
    SUBSTR(start_time, 12, 2) AS accident_hour,
    COUNT(*) AS accident_count
FROM us_accidents_project.us_accidents_sample
WHERE start_time IS NOT NULL
  AND start_time != ''
GROUP BY SUBSTR(start_time, 12, 2)
ORDER BY accident_hour;