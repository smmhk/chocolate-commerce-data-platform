{{ config(materialized='view', tags=['v1_pos']) }}

-- First observed purchase, not necessarily lifetime first purchase.
with activity as (
 select distinct unified_customer_id, date_trunc(business_order_date,month) as activity_month
 from {{ ref('fct_orders') }} where unified_customer_id is not null
), first_month as (
 select unified_customer_id,min(activity_month) as cohort_month from activity group by 1
), sizes as (
 select cohort_month,count(*) as cohort_size from first_month group by 1
), actual as (
 select f.cohort_month,a.activity_month,count(*) as active_customers
 from first_month f join activity a using(unified_customer_id) group by 1,2
), grid as (
 select s.cohort_month,s.cohort_size,activity_month
 from sizes s cross join unnest(generate_date_array(s.cohort_month,
    date_trunc(date('{{ var("analysis_end_date", "2026-10-31") }}'),month),interval 1 month)) as activity_month
)
select g.cohort_month,g.activity_month,date_diff(g.activity_month,g.cohort_month,month) as month_number,
    g.cohort_size,coalesce(a.active_customers,0) as active_customers,
    safe_divide(coalesce(a.active_customers,0),g.cohort_size) as retention_rate
from grid g left join actual a using(cohort_month,activity_month)
