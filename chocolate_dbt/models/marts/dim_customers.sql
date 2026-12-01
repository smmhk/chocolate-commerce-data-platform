{{ config(materialized='view', tags=['v1_pos']) }}

with ids as (
    select customer_id as unified_customer_id from {{ ref('stg_online_customers') }} where customer_id is not null
    union distinct
    select unified_customer_id from {{ ref('int_customer_identity') }} where unified_customer_id is not null
    union distinct
    select unified_customer_id from {{ ref('int_unified_orders') }} where unified_customer_id is not null
)
select ids.unified_customer_id, c.signup_channel, c.customer_created_at,
    c.customer_type
from ids left join {{ ref('stg_online_customers') }} c
  on ids.unified_customer_id = c.customer_id
