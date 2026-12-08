-- Bind @square_order_id as a STRING query parameter when executing the compiled SQL.
-- Read-only snapshot: run before and after ingestion and retain both results.
with raw_count as (
    select count(*) as raw_rows
    from {{ source('square', 'orders') }}
    where trim(square_order_id) = @square_order_id
),
staged_count as (
    select count(*) as staged_rows
    from {{ ref('stg_square_orders') }}
    where square_order_id = @square_order_id
)
select
    @square_order_id as square_order_id,
    raw_rows,
    staged_rows
from raw_count cross join staged_count
