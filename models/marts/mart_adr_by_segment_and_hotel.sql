with paid_bookings as (

    select *
    from {{ ref('stg_hotel_bookings') }}
    where not is_free_stay
      and adr is not null

),

hotel_types as (

    select *
    from {{ ref('hotel_types') }}

),

segment_adr as (

    select
        pb.market_segment,
        pb.hotel,
        ht.hotel_category,
        count(*) as paid_bookings_count,
        round(avg(pb.adr), 2) as avg_adr,
        round(min(pb.adr), 2) as min_adr,
        round(max(pb.adr), 2) as max_adr
    from paid_bookings as pb
    left join hotel_types as ht
        on pb.hotel = ht.hotel
    group by
        pb.market_segment,
        pb.hotel,
        ht.hotel_category

)

select *
from segment_adr
order by market_segment, hotel
