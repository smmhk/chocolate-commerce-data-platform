{{ config(materialized='view', tags=['v1_pos']) }}

select count(*) as identified_buyers,
    countif(is_repeat_customer) as repeat_buyers,
    safe_divide(countif(is_repeat_customer),count(*)) as repeat_purchase_rate,
    countif(is_cross_channel) as cross_channel_buyers,
    safe_divide(countif(is_cross_channel),count(*)) as cross_channel_rate
from {{ ref('mart_customer_repeat_purchase') }}
