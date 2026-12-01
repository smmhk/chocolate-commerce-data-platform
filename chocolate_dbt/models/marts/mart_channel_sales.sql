{{ config(materialized='view', tags=['v1_pos']) }}

with totals as (
 select channel, count(*) as order_count, sum(gross_product_sales) as gross_product_sales,
    sum(product_discount_amount) as product_discount_amount,
    sum(product_revenue) as product_revenue,sum(total_order_amount) as total_order_amount
 from {{ ref('fct_orders') }} group by channel
)
select *,safe_divide(product_revenue,order_count) as product_aov,
    safe_divide(product_revenue,sum(product_revenue) over()) as product_revenue_share
from totals
