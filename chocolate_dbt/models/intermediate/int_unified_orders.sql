{{ config(materialized='view', tags=['v1_pos']) }}

with retail_items as (
    select square_order_id, sum(gross_sales_amount) as subtotal
    from {{ ref('stg_square_order_items') }} group by square_order_id
), online as (
    select concat('ONLINE:',o.order_id) as unified_order_id,
        o.order_id, o.square_order_id, 'ONLINE' as channel, o.order_status,
        case when o.customer_type = 'GUEST' then null else o.customer_id end as unified_customer_id,
        cast(null as string) as square_customer_id,
        cast(null as string) as square_location_id,
        'ONLINE' as store_id,
        o.order_created_at as business_order_at, o.order_date as business_order_date,
        cast(null as timestamp) as square_created_at, cast(null as timestamp) as square_closed_at,
        cast(o.subtotal as numeric) as gross_product_sales,
        cast(o.discount_amount as numeric) as product_discount_amount,
        (cast(o.subtotal as numeric) - cast(o.discount_amount as numeric)) as product_revenue,
        cast(o.tax_amount as numeric) as tax_amount,
        cast(o.shipping_amount as numeric) as shipping_amount,
        cast(o.total_amount as numeric) as total_order_amount,
        'CAD' as currency,
        cast(null as numeric) as net_amount_due,
        'LOVABLE_ONLINE' as source_system
    from {{ ref('stg_online_orders') }} o
), retail as (
    select concat('RETAIL:',o.order_id) as unified_order_id,
        o.order_id, o.square_order_id, 'RETAIL' as channel, o.order_status,
        case when b.source_customer_id = c.unified_customer_id then c.unified_customer_id end as unified_customer_id,
        o.square_customer_id, o.square_location_id, b.store_id,
        b.business_order_at, b.business_order_date,
        o.square_created_at, o.square_closed_at,
        i.subtotal as gross_product_sales,
        o.discount_amount as product_discount_amount,
        i.subtotal - o.discount_amount as product_revenue,
        o.tax_amount, cast(0 as numeric) as shipping_amount,
        o.total_amount as total_order_amount, o.currency, o.net_amount_due,
        'SQUARE_SANDBOX' as source_system
    from {{ ref('stg_square_orders') }} o
    left join {{ ref('stg_pos_order_business_context') }} b
      on o.order_id = b.order_id and o.square_order_id = b.square_order_id
    left join retail_items i on o.square_order_id = i.square_order_id
    left join {{ ref('int_customer_identity') }} c on o.square_customer_id = c.square_customer_id
)
select * from online
union all
select * from retail
