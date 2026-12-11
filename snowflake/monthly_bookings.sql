-- Monthly bookings and cancellation rate by hotel and arrival month.
-- Source: HOTEL_DB.PUBLIC.HOTEL_BOOKINGS (119,390 rows).
-- Matches the DuckDB mart mart_monthly_bookings_by_hotel.
WITH cleaned AS (
    SELECT
        TRIM(hotel::VARCHAR) AS hotel,
        TRY_CAST(NULLIF(NULLIF(TRIM(is_canceled::VARCHAR), 'NULL'), 'NA') AS INTEGER) AS is_canceled,
        TO_DATE(
            arrival_date_year::VARCHAR || '-' ||
            TRIM(arrival_date_month::VARCHAR) || '-' ||
            LPAD(TRIM(arrival_date_day_of_month::VARCHAR), 2, '0'),
            'YYYY-MMMM-DD'
        ) AS arrival_date
    FROM HOTEL_DB.PUBLIC.HOTEL_BOOKINGS
)
SELECT
    hotel,
    DATE_TRUNC('month', arrival_date) AS arrival_month,
    COUNT(*) AS total_bookings,
    SUM(COALESCE(is_canceled, 0)) AS canceled_bookings,
    ROUND(
        SUM(COALESCE(is_canceled, 0))::NUMBER(18, 6) / NULLIF(COUNT(*), 0),
        4
    ) AS cancellation_rate
FROM cleaned
GROUP BY
    hotel,
    DATE_TRUNC('month', arrival_date)
ORDER BY
    hotel,
    arrival_month;
