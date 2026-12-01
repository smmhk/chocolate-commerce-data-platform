{{ config(materialized='view', tags=['v1_pos']) }}

with source as (
    select * from {{ source('square','orders') }}
), flattened as (
    select nullif(trim(square_order_id), '') as square_order_id,
        nullif(trim(json_value(payload, '$.reference_id')), '') as order_id, item,
        ingested_at, orchestrator, pipeline_run_id
    from source
    cross join unnest(json_query_array(payload, '$.line_items')) as item
), cleaned as (
    select
        concat(square_order_id, ':', nullif(trim(json_value(item, '$.uid')), '')) as order_item_key,
        square_order_id, order_id,
        nullif(trim(json_value(item, '$.uid')), '') as line_item_id,
        nullif(trim(json_value(item, '$.catalog_object_id')), '') as square_catalog_object_id,
        nullif(trim(json_value(item, '$.name')), '') as product_name,
        nullif(trim(json_value(item, '$.variation_name')), '') as variation_name,
        safe_cast(json_value(item, '$.quantity') as numeric) as quantity,
        safe_cast(json_value(item, '$.base_price_money.amount') as numeric) / 100 as unit_price,
        safe_cast(json_value(item, '$.gross_sales_money.amount') as numeric) / 100 as gross_sales_amount,
        safe_cast(json_value(item, '$.total_discount_money.amount') as numeric) / 100 as discount_amount,
        safe_cast(json_value(item, '$.total_tax_money.amount') as numeric) / 100 as tax_amount,
        safe_cast(json_value(item, '$.total_money.amount') as numeric) / 100 as line_total,
        nullif(trim(json_value(item, '$.total_money.currency')), '') as currency,
        ingested_at, orchestrator, pipeline_run_id
    from flattened
)
select * from cleaned
