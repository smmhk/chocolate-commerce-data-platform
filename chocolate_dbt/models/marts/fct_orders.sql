{{ config(materialized='view', tags=['v1_pos']) }}

-- Grain: one completed purchase within the defined reporting period.
-- Not captured cash, not refund-adjusted net revenue.
select * from {{ ref('int_unified_orders') }}
where order_status = 'COMPLETED'
  and business_order_date between date('{{ var("analysis_start_date", "2025-01-01") }}')
      and date('{{ var("analysis_end_date", "2026-10-31") }}')
