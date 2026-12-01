{{ config(materialized='view', tags=['v1_pos']) }}

select business_order_date, channel,
    count(*) as order_count, sum(gross_product_sales) as gross_product_sales,
    sum(product_discount_amount) as product_discount_amount,
    sum(product_revenue) as product_revenue, sum(total_order_amount) as total_order_amount,
    safe_divide(sum(product_revenue),count(*)) as product_aov
from {{ ref('fct_orders') }} group by 1,2
