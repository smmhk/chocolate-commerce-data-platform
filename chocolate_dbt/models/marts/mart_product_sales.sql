{{ config(materialized='view', tags=['v1_pos']) }}

with totals as (
 select channel, sku, sum(quantity) as units_sold, count(distinct unified_order_id) as order_count,
    sum(gross_product_sales) as gross_product_sales,
    sum(product_discount_amount) as product_discount_amount,sum(product_revenue) as product_revenue
 from {{ ref('fct_sales') }} group by 1,2
)
select t.*, p.product_name,p.category,
    safe_divide(t.product_revenue,sum(t.product_revenue) over(partition by t.channel)) as channel_product_revenue_share,
    dense_rank() over(partition by t.channel order by t.product_revenue desc) as channel_revenue_rank
from totals t left join {{ ref('dim_products') }} p using(sku)
