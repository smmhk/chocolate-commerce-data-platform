{{ config(materialized='view', tags=['v1_pos']) }}

-- Grain: one row per active or historical Square catalog variation present in raw snapshot.
with source as (
    select * from {{ source('square','catalog_objects') }}
), candidates as (
    select v as variation, payload as parent_item, 1 as priority,
        ingested_at, orchestrator, pipeline_run_id
    from source
    cross join unnest(json_query_array(payload, '$.item_data.variations')) as v
    where object_type = 'ITEM'
    union all
    select payload, cast(null as string), 2,
        ingested_at, orchestrator, pipeline_run_id
    from source where object_type = 'ITEM_VARIATION'
), cleaned as (
    select
        nullif(trim(json_value(variation, '$.id')), '') as square_catalog_object_id,
        coalesce(nullif(trim(json_value(variation, '$.item_variation_data.item_id')), ''), nullif(trim(json_value(parent_item, '$.id')), '')) as square_item_id,
        nullif(trim(json_value(variation, '$.item_variation_data.sku')), '') as sku,
        nullif(trim(json_value(parent_item, '$.item_data.name')), '') as product_name,
        nullif(trim(json_value(variation, '$.item_variation_data.name')), '') as variation_name,
        safe_cast(json_value(variation, '$.item_variation_data.price_money.amount') as numeric) / 100 as catalog_price,
        nullif(trim(json_value(variation, '$.item_variation_data.price_money.currency')), '') as currency,
        safe_cast(json_value(variation, '$.version') as int64) as catalog_version,
        coalesce(safe_cast(json_value(variation, '$.is_deleted') as bool), false) as is_deleted,
        priority, ingested_at, orchestrator, pipeline_run_id
    from candidates
)
select * except(priority) from cleaned
qualify row_number() over(partition by square_catalog_object_id
    order by catalog_version desc nulls last, priority, ingested_at desc) = 1
