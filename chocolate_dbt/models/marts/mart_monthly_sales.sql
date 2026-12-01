{{ config(materialized='view', tags=['v1_pos']) }}

with calendar as (
    select month from unnest(generate_date_array(
        date_trunc(date('{{ var("analysis_start_date", "2025-01-01") }}'),month),
        date_trunc(date('{{ var("analysis_end_date", "2026-10-31") }}'),month),
        interval 1 month)) as month
), channels as (select 'ONLINE' as channel union all select 'RETAIL'),
monthly as (
    select date_trunc(business_order_date,month) as month, channel,
        count(*) as order_count, sum(product_revenue) as product_revenue,
        sum(total_order_amount) as total_order_amount
    from {{ ref('fct_orders') }} group by 1,2
), filled as (
    select c.month, ch.channel, coalesce(m.order_count,0) as order_count,
        coalesce(m.product_revenue,0) as product_revenue,
        coalesce(m.total_order_amount,0) as total_order_amount
    from calendar c cross join channels ch left join monthly m
      on c.month = m.month and ch.channel = m.channel
)
select a.*, safe_divide(a.product_revenue,a.order_count) as product_aov,
    p.product_revenue as prior_year_product_revenue,
    safe_divide(a.product_revenue-p.product_revenue,p.product_revenue) as yoy_growth_rate
from filled a left join filled p
 on p.month = date_sub(a.month,interval 1 year) and p.channel = a.channel
