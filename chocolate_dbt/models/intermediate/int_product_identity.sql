{{ config(materialized='view', tags=['v1_pos']) }}

-- A Square catalog object is a variation, not the parent item.
select s.square_catalog_object_id, s.square_item_id, s.sku,
    o.product_id, coalesce(o.product_name,s.product_name) as product_name,
    o.category, o.active_status,
    o.square_catalog_object_id as online_mapped_variation_id
from {{ ref('stg_square_products') }} s
left join {{ ref('stg_online_products') }} o on s.sku = o.sku
