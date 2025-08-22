CREATE TABLE uber_data (
    request_id BIGINT PRIMARY KEY,
    pickup_point TEXT,
    driver_id DOUBLE PRECISION,
    status VARCHAR(50),
    request_timestamp TIMESTAMP,
    drop_timestamp TIMESTAMP
);

copy uber_data from 'E:\LABMENTICX_PROJECT\PROJECT_2\Uber Request Data.csv' WITH (FORMAT CSV, HEADER TRUE, NULL 'NA');

select * from uber_data;

-- --- Step 1: Count the number of nulls in each column ---
-- This is a fundamental step to understand the scale of the null issue.
-- It doesn't lose any data, but instead provides a summary.
SELECT
    COUNT(*) AS total_requests,
    COUNT(CASE WHEN "driver_id" IS NULL THEN 1 END) AS requests_without_driver,
    COUNT(CASE WHEN "drop_timestamp" IS NULL THEN 1 END) AS incomplete_trips
FROM uber_data;
-- --- Step 2: Analyze the relationship between nulls and other columns ---
-- This query links the null values to the 'Status' column to find the cause of the gap.
-- This is a powerful way to handle the nulls without losing information.
SELECT
    "status",
    COUNT(*) AS request_count
FROM uber_data
WHERE
    "driver_id" IS NULL OR "drop_timestamp" IS NULL
GROUP BY
    "status";
-- --- Step 3: Analyze the gap by pickup point and time of day ---
-- This query provides a more detailed breakdown of the supply-demand gap.
SELECT
    "pickup_point",
    EXTRACT(HOUR FROM "request_timestamp") AS request_hour,
    COUNT(CASE WHEN "status" = 'Trip Completed' THEN 1 END) AS completed_trips,
    COUNT(CASE WHEN "status" != 'Trip Completed' THEN 1 END) AS unfulfilled_requests
FROM
    uber_data
GROUP BY
    "pickup_point",
    request_hour
ORDER BY
    unfulfilled_requests DESC;

-- --- Step 4: Displaying a table with descriptive values instead of nulls ---
-- This is for reporting purposes and makes the data more readable.
-- It doesn't modify the data in the table, so no data is lost.
SELECT
    "request_id",
    "pickup_point",
    COALESCE(CAST("driver_id" AS TEXT), 'No Driver Assigned') AS "Driver id",
    "status",
    "request_timestamp",
    COALESCE(CAST("drop_timestamp" AS TEXT), 'Not Completed') AS "Drop timestamp"
FROM
    uber_data;



