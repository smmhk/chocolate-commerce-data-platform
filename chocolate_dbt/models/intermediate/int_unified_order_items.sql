{{ config(materialized='view', tags=['v1_pos']) }}

-- Order-level ONLINE discounts are allocated to lines in cents.
-- Largest remainder with a deterministic tie-break; all current line discounts are zero.
with online_base as (
    select o.unified_order_id, o.order_id,
        concat('ONLINE:',i.source_record_id) as unified_order_item_id,
        i.source_record_id as line_item_id,
        cast(null as string) as square_catalog_object_id,
        i.sku, i.product_name, i.category,
        cast(i.quantity as numeric) as quantity, cast(i.unit_price as numeric) as unit_price,
        (cast(i.quantity as numeric) * cast(i.unit_price as numeric)) as gross_product_sales,
        cast(round(o.product_discount_amount * 100) as int64) as order_discount_cents,
        cast(round(cast(i.quantity as numeric) * cast(i.unit_price as numeric) * 100) as int64) as gross_cents
    from {{ ref('stg_online_order_items') }} i
    join {{ ref('int_unified_orders') }} o on o.unified_order_id = concat('ONLINE:',i.order_id)
    where o.order_status = 'COMPLETED'
), weighted as (
    select *, sum(gross_cents) over(partition by unified_order_id) as order_gross_cents
    from online_base
), allocated as (
    select *,
        case when order_gross_cents = 0 and order_discount_cents = 0 then cast(0 as numeric)
             else safe_divide(cast(order_discount_cents as numeric)*gross_cents,order_gross_cents) end as exact_discount_cents
    from weighted
), floored as (
    select *, cast(floor(exact_discount_cents) as int64) as floor_cents
    from allocated
), ranked as (
    select *,
        order_discount_cents - sum(floor_cents) over(partition by unified_order_id) as cents_remaining,
        row_number() over(partition by unified_order_id
          order by exact_discount_cents-floor_cents desc, unified_order_item_id) as remainder_rank
    from floored
), online_final as (
    select unified_order_id, order_id, unified_order_item_id, line_item_id,
        square_catalog_object_id, sku, product_name, category, quantity, unit_price,
        gross_product_sales,
        cast(floor_cents + if(remainder_rank <= cents_remaining,1,0) as numeric)/100 as product_discount_amount,
        cast(null as numeric) as line_tax_amount,
        cast(null as numeric) as tax_inclusive_line_total
    from ranked
), retail_final as (
    select o.unified_order_id, o.order_id,
        concat('RETAIL:',i.order_item_key) as unified_order_item_id,
        i.line_item_id, i.square_catalog_object_id, p.sku, i.product_name, p.category,
        i.quantity, i.unit_price, i.gross_sales_amount as gross_product_sales,
        i.discount_amount as product_discount_amount,
        i.tax_amount as line_tax_amount, i.line_total as tax_inclusive_line_total
    from {{ ref('stg_square_order_items') }} i
    join {{ ref('int_unified_orders') }} o on o.unified_order_id = concat('RETAIL:',i.order_id)
      and o.square_order_id = i.square_order_id
    left join {{ ref('int_product_identity') }} p on i.square_catalog_object_id = p.square_catalog_object_id
    where o.order_status = 'COMPLETED'
), combined as (
    select * from online_final union all select * from retail_final
)
select *, gross_product_sales-product_discount_amount as product_revenue
from combined
