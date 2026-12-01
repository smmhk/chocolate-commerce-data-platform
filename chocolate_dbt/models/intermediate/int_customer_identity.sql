{{ config(materialized='view', tags=['v1_pos']) }}

with candidates as (
    select square_customer_id, source_customer_id, 'SQUARE_REFERENCE_ID' as mapping_source
    from {{ ref('stg_square_customers') }}
    where square_customer_id is not null and source_customer_id is not null
    union all
    select square_customer_id, customer_id, 'ONLINE_EXPLICIT_MAPPING'
    from {{ ref('stg_online_customers') }}
    where square_customer_id is not null and customer_id is not null
), checked as (
    select square_customer_id,
        count(distinct source_customer_id) as candidate_count,
        case when count(distinct source_customer_id) = 1 then min(source_customer_id) end as unified_customer_id
    from candidates group by square_customer_id
)
select * from checked
