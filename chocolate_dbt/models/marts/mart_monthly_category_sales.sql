{{ config(materialized='view', tags=['v1_pos']) }}

select date_trunc(f.business_order_date,month) as month,f.channel,
    coalesce(f.category,p.category) as category,
    sum(f.quantity) as units_sold,sum(f.product_revenue) as product_revenue,
    count(distinct f.unified_order_id) as order_count
from {{ ref('fct_sales') }} f left join {{ ref('dim_products') }} p using(sku)
group by 1,2,3
