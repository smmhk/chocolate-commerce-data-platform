{{ config(materialized='view', tags=['v1_pos']) }}

-- Fixed comparable window from blueprint: Jan-Oct 2025 vs Jan-Oct 2026.
with totals as (
 select channel, extract(year from business_order_date) as sales_year,
    sum(product_revenue) as product_revenue, count(*) as order_count
 from {{ ref('fct_orders') }}
 where extract(month from business_order_date) between 1 and 10
   and extract(year from business_order_date) in (2025,2026)
 group by 1,2
), pivoted as (
 select channel,
    sum(if(sales_year=2025,product_revenue,0)) as revenue_2025,
    sum(if(sales_year=2026,product_revenue,0)) as revenue_2026,
    sum(if(sales_year=2025,order_count,0)) as orders_2025,
    sum(if(sales_year=2026,order_count,0)) as orders_2026
 from totals group by channel
)
select *,safe_divide(revenue_2026-revenue_2025,revenue_2025) as yoy_growth_rate from pivoted
