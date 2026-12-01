{{ config(materialized='view', tags=['v1_pos']) }}

select
    nullif(trim(order_id), '') as order_id,
    nullif(trim(square_order_id), '') as square_order_id,
    safe_cast(business_order_at as timestamp) as business_order_at,
    date(safe_cast(business_order_at as timestamp), 'America/Vancouver') as business_order_date,
    nullif(trim(source_customer_id), '') as source_customer_id,
    nullif(trim(store_id), '') as store_id,
    nullif(trim(expected_square_location_id), '') as expected_square_location_id,
    source_subtotal, source_tax_amount, source_total_amount
from {{ ref('pos_order_business_context') }}
