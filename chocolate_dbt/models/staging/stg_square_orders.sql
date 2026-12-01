{{ config(materialized='view', tags=['v1_pos']) }}

with source as (
    select * from {{ source('square', 'orders') }}
), cleaned as (
    select
        nullif(trim(square_order_id), '') as square_order_id,
        nullif(trim(json_value(payload, '$.reference_id')), '') as order_id,
        nullif(trim(json_value(payload, '$.location_id')), '') as square_location_id,
        nullif(trim(json_value(payload, '$.customer_id')), '') as square_customer_id,
        'RETAIL' as channel,
        upper(nullif(trim(json_value(payload, '$.state')), '')) as order_status,
        safe_cast(json_value(payload, '$.total_money.amount') as numeric) / 100 as total_amount,
        safe_cast(json_value(payload, '$.total_tax_money.amount') as numeric) / 100 as tax_amount,
        safe_cast(json_value(payload, '$.total_discount_money.amount') as numeric) / 100 as discount_amount,
        safe_cast(json_value(payload, '$.total_tip_money.amount') as numeric) / 100 as tip_amount,
        safe_cast(json_value(payload, '$.total_service_charge_money.amount') as numeric) / 100 as service_charge_amount,
        safe_cast(json_value(payload, '$.total_card_surcharge_money.amount') as numeric) / 100 as card_surcharge_amount,
        safe_cast(json_value(payload, '$.net_amount_due_money.amount') as numeric) / 100 as net_amount_due,
        nullif(trim(json_value(payload, '$.total_money.currency')), '') as currency,
        array_length(json_query_array(payload, '$.line_items')) as line_item_count,
        safe_cast(json_value(payload, '$.created_at') as timestamp) as square_created_at,
        safe_cast(json_value(payload, '$.updated_at') as timestamp) as square_updated_at,
        safe_cast(json_value(payload, '$.closed_at') as timestamp) as square_closed_at,
        ingested_at, orchestrator, pipeline_run_id
    from source
)
select * from cleaned
