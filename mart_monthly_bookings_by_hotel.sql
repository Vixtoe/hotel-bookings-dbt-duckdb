with bookings as (

    select *
    from {{ ref('stg_hotel_bookings') }}

),

hotel_types as (

    select *
    from {{ ref('hotel_types') }}

),

monthly_agg as (

    select
        b.hotel,
        ht.hotel_category,
        cast(date_trunc('month', b.arrival_date) as date) as arrival_month,
        count(*) as total_bookings,
        sum(cast(b.is_canceled as integer)) as canceled_bookings,
        round(
            avg(cast(b.is_canceled as double)),
            4
        ) as cancellation_rate
    from bookings as b
    left join hotel_types as ht
        on b.hotel = ht.hotel
    group by
        b.hotel,
        ht.hotel_category,
        date_trunc('month', b.arrival_date)

)

select *
from monthly_agg
order by arrival_month, hotel
