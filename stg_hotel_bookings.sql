with source_data as (

    select *
    from {{ source('raw', 'hotel_bookings') }}

)

select
    hotel,
    is_canceled,
    lead_time,
    stays_in_weekend_nights,
    stays_in_week_nights,
    adults,
    cast(coalesce(nullif(trim(cast(children as varchar)), 'NULL'), '0') as integer) as children,
    babies,
    meal,
    nullif(trim(cast(country as varchar)), 'NULL') as country,
    market_segment,
    distribution_channel,
    is_repeated_guest,
    previous_cancellations,
    previous_bookings_not_canceled,
    reserved_room_type,
    assigned_room_type,
    booking_changes,
    deposit_type,
    nullif(trim(cast(agent as varchar)), 'NULL') as agent,
    days_in_waiting_list,
    customer_type,
    cast(adr as double) as adr,
    (cast(adr as double) = 0) as is_free_stay,
    required_car_parking_spaces,
    total_of_special_requests,
    reservation_status,
    cast(reservation_status_date as date) as reservation_status_date,
    strptime(
        cast(arrival_date_year as varchar) || '-' ||
        arrival_date_month || '-' ||
        cast(arrival_date_day_of_month as varchar),
        '%Y-%B-%d'
    )::date as arrival_date

from source_data
