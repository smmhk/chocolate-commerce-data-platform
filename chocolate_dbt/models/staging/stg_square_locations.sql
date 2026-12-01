{{ config(materialized='view', tags=['v1_pos']) }}

select
    nullif(trim(square_location_id), '') as square_location_id,
    nullif(trim(json_value(payload, '$.name')), '') as location_name,
    nullif(trim(json_value(payload, '$.status')), '') as location_status,
    nullif(trim(json_value(payload, '$.type')), '') as location_type,
    nullif(trim(json_value(payload, '$.timezone')), '') as timezone,
    nullif(trim(json_value(payload, '$.address.locality')), '') as city,
    nullif(trim(json_value(payload, '$.address.administrative_district_level_1')), '') as province,
    nullif(trim(json_value(payload, '$.address.country')), '') as country,
    ingested_at, orchestrator, pipeline_run_id
from {{ source('square','locations') }}
