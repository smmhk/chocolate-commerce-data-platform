{{ config(materialized='view', tags=['v1_pos']) }}

select 'ONLINE' as store_id, 'Online Store' as store_name,
    'ONLINE' as channel, cast(null as string) as square_location_id,
    cast(null as string) as city, cast(null as string) as province,
    'America/Vancouver' as timezone
union all
select m.store_id, m.store_name, 'RETAIL', m.square_location_id,
    l.city, l.province, l.timezone
from {{ ref('pos_store_mapping') }} m
left join {{ ref('stg_square_locations') }} l using(square_location_id)
