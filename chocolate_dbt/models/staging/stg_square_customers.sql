{{ config(materialized='view', tags=['v1_pos']) }}

select
    nullif(trim(square_customer_id), '') as square_customer_id,
    nullif(trim(json_value(payload, '$.reference_id')), '') as source_customer_id,
    safe_cast(json_value(payload, '$.created_at') as timestamp) as square_created_at,
    safe_cast(json_value(payload, '$.updated_at') as timestamp) as square_updated_at,
    ingested_at, orchestrator, pipeline_run_id
from {{ source('square','customers') }}
