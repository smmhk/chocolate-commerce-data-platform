{{ config(materialized='view', tags=['v1_pos']) }}

select unified_customer_id,
    count(*) as order_count, min(business_order_date) as first_observed_purchase_date,
    max(business_order_date) as last_observed_purchase_date,
    sum(product_revenue) as product_revenue,
    countif(channel='ONLINE') as online_orders,countif(channel='RETAIL') as retail_orders,
    count(*) >= 2 as is_repeat_customer,
    countif(channel='ONLINE')>0 and countif(channel='RETAIL')>0 as is_cross_channel
from {{ ref('fct_orders') }}
where unified_customer_id is not null group by unified_customer_id
