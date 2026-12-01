{{ config(materialized='view', tags=['v1_pos']) }}

-- Fixed as-of date is the end of the analysis window, not current_date().
with base as (
 select unified_customer_id,
    date_diff(date('{{ var("analysis_end_date", "2026-10-31") }}'),last_observed_purchase_date,day) as recency_days,
    order_count as frequency, product_revenue as monetary
 from {{ ref('mart_customer_repeat_purchase') }}
), scored as (
 select *,
    ntile(5) over(order by recency_days desc,unified_customer_id) as r_score,
    ntile(5) over(order by frequency,unified_customer_id) as f_score,
    ntile(5) over(order by monetary,unified_customer_id) as m_score
 from base
)
select *, concat(cast(r_score as string),cast(f_score as string),cast(m_score as string)) as rfm_score,
    case when r_score >= 4 and f_score >= 4 and m_score >= 4 then 'CHAMPIONS'
         when r_score <= 2 and f_score >= 3 then 'AT_RISK'
         when r_score <= 2 then 'LOW_RECENCY'
         when f_score >= 4 then 'LOYAL'
         else 'OTHER' end as rfm_segment
from scored
