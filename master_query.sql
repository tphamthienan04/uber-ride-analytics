-- ============================================================================
-- PROJECT: UBER RIDE ANALYTICS 2024
-- AUTHOR: AN TRAN (ASHLEY)
-- DESCRIPTION: End-to-end SQL script for data profiling, quality validation, 
--              and exploratory data analysis (EDA).
-- ============================================================================

-- ============================================================================
-- PART 1: DATA PROFILING & QUALITY VALIDATION
-- ============================================================================

-- 1.1 Check Booking ID Uniqueness (Identify ID Collision)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT "Booking ID") AS unique_booking
FROM ncr_ride_bookings;

SELECT 
    "Booking ID", 
    COUNT(*) AS frequency
FROM ncr_ride_bookings 
GROUP BY "Booking ID" 
HAVING COUNT(*) > 1;

-- Review 2 specific cases of duplicate booking ID
SELECT *
FROM ncr_ride_bookings 
WHERE "Booking ID" IN ('"CNR2687237"','"CNR5380412"');


-- 1.2 Check Temporal Span
SELECT 
    MIN("Date") AS start_date, 
    MAX("Date") AS end_date, 
    COUNT(DISTINCT "Date") AS total_days
FROM ncr_ride_bookings;


-- 1.3 Check Location Integrity & Whitespace Anomalies
SELECT 
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Pickup Location")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_pickup,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Drop Location")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_drop,
    SUM(CASE WHEN "Pickup Location" <> TRIM("Pickup Location") THEN 1 ELSE 0 END) AS whitespace_pickup,
    SUM(CASE WHEN "Drop Location" <> TRIM("Drop Location") THEN 1 ELSE 0 END) AS whitespace_drop
FROM ncr_ride_bookings;


-- 1.4 Null Values Distribution Analysis
SELECT
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Vehicle Type")), 'null') IS NULL THEN 1 ELSE 0 END) AS value_type_null,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Booking Status")), 'null') IS NULL THEN 1 ELSE 0 END) AS booking_status_null,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Booking Value")), 'null') IS NULL THEN 1 ELSE 0 END) AS booking_value_null,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Ride Distance")), 'null') IS NULL THEN 1 ELSE 0 END) AS ride_distance_null,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Avg VTAT")), 'null') IS NULL THEN 1 ELSE 0 END) AS avg_vtat__null,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Reason for cancelling by Customer")), 'null') IS NULL THEN 1 ELSE 0 END) AS cancel_reason__null
FROM ncr_ride_bookings;

-- 1.5 Deep-dive Nulls by Booking Status (Financial & Operational Rules)
SELECT 
    "Booking Status",
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Booking Value")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_revenue_count,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Ride Distance")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_distance_count
FROM ncr_ride_bookings
GROUP BY "Booking Status";

-- Analyze "Incomplete" status reasons
SELECT 
    "Incomplete Rides Reason", 
    COUNT(*) AS frequency
FROM ncr_ride_bookings
WHERE "Booking Status" = 'Incomplete'
GROUP BY "Incomplete Rides Reason"
ORDER BY frequency DESC;

-- Wait Time (VTAT) & Transit Time (CTAT) Validation
SELECT 
    "Booking Status",
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Avg VTAT")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_vtat_count
FROM ncr_ride_bookings
GROUP BY "Booking Status";

SELECT 
    "Booking Status",
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Avg CTAT")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_ctat_count,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Avg CTAT")), 'null') IS NOT NULL THEN 1 ELSE 0 END) AS active_transit_count
FROM ncr_ride_bookings
GROUP BY "Booking Status";

-- Ratings & Feedback Trigger Validation
SELECT 
    "Booking Status",
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Driver Ratings")), 'null') IS NOT NULL THEN 1 ELSE 0 END) AS has_driver_rating,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Customer Rating")), 'null') IS NOT NULL THEN 1 ELSE 0 END) AS has_customer_rating
FROM ncr_ride_bookings
GROUP BY "Booking Status";

-- Customer Cancellation Reason Validation
SELECT 
    "Booking Status",
    COUNT(*) AS total_rows,
    SUM(CASE WHEN NULLIF(TRIM(LOWER("Reason for cancelling by Customer")), 'null') IS NULL THEN 1 ELSE 0 END) AS null_reason_count
FROM ncr_ride_bookings
GROUP BY "Booking Status";


-- 1.6 Logical Integrity & Casing Standardization Check (Wrong Values)
SELECT 
    SUM(CASE WHEN "Booking Status" = 'Cancelled by Customer' AND "Avg CTAT" > 0 THEN 1 ELSE 0 END) AS illogical_ctat,
    SUM(CASE WHEN "Ride Distance" < 0 THEN 1 ELSE 0 END) AS neg_distance,
    SUM(CASE WHEN "Booking Value" < 0 THEN 1 ELSE 0 END) AS neg_revenue
FROM ncr_ride_bookings;

SELECT "Booking Status", COUNT(*) AS frequency FROM ncr_ride_bookings GROUP BY "Booking Status";
SELECT "Vehicle Type", COUNT(*) AS frequency FROM ncr_ride_bookings GROUP BY "Vehicle Type";
SELECT "Payment Method", COUNT(*) AS frequency FROM ncr_ride_bookings GROUP BY "Payment Method";


-- ============================================================================
-- PART 2: EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================================

-- 2.1 Overall Performance & Funnel Leakage (The Supply-Side Bottleneck)
SELECT 
    COUNT(DISTINCT "Booking ID" || '_' || "Date" || '_' || "Customer ID") AS unique_true_bookings,
    
    -- Completion & Cancellation Rates (%)
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" LIKE 'Cancelled%' THEN 1 ELSE 0 END) / COUNT(*), 2) AS overall_cancellation_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Cancelled by Customer' THEN 1 ELSE 0 END) / COUNT(*), 2) AS customer_cancellation_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Cancelled by Driver' THEN 1 ELSE 0 END) / COUNT(*), 2) AS driver_cancellation_rate_pct,
    
    -- Financial & Operational Metrics
    ROUND(AVG(CASE WHEN TRIM(LOWER("Booking Value")) NOT IN ('null', '') THEN TRIM(LOWER("Booking Value")) END), 2) AS avg_booking_value,
    ROUND(SUM(CASE WHEN TRIM(LOWER("Booking Value")) NOT IN ('null', '') THEN TRIM(LOWER("Booking Value")) END), 2) AS total_revenue,
    ROUND(AVG(CASE WHEN TRIM(LOWER("Ride Distance")) NOT IN ('null', '') THEN TRIM(LOWER("Ride Distance")) END), 2) AS avg_ride_distance_km,
    ROUND(AVG(CASE WHEN TRIM(LOWER("Avg VTAT")) NOT IN ('null', '') THEN TRIM(LOWER("Avg VTAT")) END), 2) AS avg_vtat_minutes
FROM ncr_ride_bookings;


-- 2.2 Fleet Availability & Vehicle Tier Performance
SELECT 
    "Vehicle Type",
    COUNT(DISTINCT "Booking ID" || '_' || "Date" || '_' || "Customer ID") AS total_rides,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Cancelled by Customer' THEN 1 ELSE 0 END) / COUNT(*), 2) AS customer_cancellation_rate_pct,
    ROUND(AVG(CASE WHEN TRIM(LOWER("Avg VTAT")) NOT IN ('null', '') THEN TRIM(LOWER("Avg VTAT")) END), 2) AS avg_vtat_minutes,
    ROUND(SUM(CASE WHEN TRIM(LOWER("Booking Value")) NOT IN ('null', '') THEN TRIM(LOWER("Booking Value")) END), 2) AS total_revenue
FROM ncr_ride_bookings
GROUP BY "Vehicle Type"
ORDER BY total_rides DESC;


-- 2.3 Payment Ecosystem Preferences
SELECT 
    "Payment Method",
    COUNT(DISTINCT "Booking ID" || '_' || "Date" || '_' || "Customer ID") AS total_rides,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(SUM(CASE WHEN TRIM(LOWER("Booking Value")) NOT IN ('null', '') THEN TRIM(LOWER("Booking Value")) END), 2) AS total_revenue
FROM ncr_ride_bookings
GROUP BY "Payment Method"
ORDER BY total_rides DESC;


-- 2.4 Demand Hotspots (Top 10 Pickup Locations)
SELECT 
    "Pickup Location",
    COUNT(DISTINCT "Booking ID" || '_' || "Date" || '_' || "Customer ID") AS total_rides,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(AVG(CASE WHEN TRIM(LOWER("Avg VTAT")) NOT IN ('null', '') THEN TRIM(LOWER("Avg VTAT")) END), 2) AS avg_vtat_minutes
FROM ncr_ride_bookings
GROUP BY "Pickup Location"
ORDER BY total_rides DESC
LIMIT 10; 


-- 2.5 Temporal Trends & Peak Hour Dynamics
SELECT 
    SUBSTRING("Time", 1, 2) AS ride_hour,
    COUNT(DISTINCT "Booking ID" || '_' || "Date" || '_' || "Customer ID") AS total_rides,
    ROUND(100.0 * SUM(CASE WHEN "Booking Status" = 'No Driver Found' THEN 1 ELSE 0 END) / COUNT(*), 2) AS no_driver_rate_pct,
    ROUND(AVG(CASE WHEN TRIM(LOWER("Avg VTAT")) NOT IN ('null', '') THEN TRIM(LOWER("Avg VTAT")) END), 2) AS avg_vtat_minutes
FROM ncr_ride_bookings
GROUP BY ride_hour
ORDER BY ride_hour ASC;
