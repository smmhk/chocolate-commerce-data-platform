{{ config(materialized='view', tags=['v1_pos']) }}

-- Grain: one line item within a completed order; never repeat order_total here.
select i.*, o.channel, o.store_id, o.unified_customer_id,
    o.business_order_at, o.business_order_date, o.currency
from {{ ref('int_unified_order_items') }} i
join {{ ref('fct_orders') }} o using(unified_order_id)
