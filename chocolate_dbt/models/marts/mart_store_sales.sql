{{ config(materialized='view', tags=['v1_pos']) }}

select o.store_id,s.store_name, s.city, count(*) as order_count,
    sum(o.product_revenue) as product_revenue, sum(o.total_order_amount) as total_order_amount,
    safe_divide(sum(o.product_revenue),count(*)) as product_aov
from {{ ref('fct_orders') }} o left join {{ ref('dim_stores') }} s using(store_id)
where o.channel = 'RETAIL' group by 1,2,3
