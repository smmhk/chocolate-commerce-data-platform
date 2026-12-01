{{ config(materialized='view', tags=['v1_pos']) }}

select f.store_id,s.store_name,f.sku,p.product_name,p.category,
    sum(f.quantity) as units_sold, sum(f.product_revenue) as product_revenue,
    count(distinct f.unified_order_id) as order_count
from {{ ref('fct_sales') }} f
left join {{ ref('dim_stores') }} s using(store_id)
left join {{ ref('dim_products') }} p using(sku)
where f.channel='RETAIL' group by 1,2,3,4,5
