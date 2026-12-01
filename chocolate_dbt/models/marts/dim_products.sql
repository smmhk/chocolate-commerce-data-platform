{{ config(materialized='view', tags=['v1_pos']) }}

select sku, product_id, product_name, category,
    price as current_catalog_price, active_status
from {{ ref('stg_online_products') }}
