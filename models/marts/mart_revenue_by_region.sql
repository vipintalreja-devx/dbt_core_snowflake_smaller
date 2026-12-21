{{ config(
    materialized='table',
    transient=false,
    cluster_by=['billing_month']
) }}
-- Billed and collected per region per month (a permanent table: kept with Time Travel and Fail-safe).
select
    i.billing_month,
    nvl(r.region_name, 'UNKNOWN')               as region_name,
    count(distinct f.invoice_id)                as invoices,
    sum(f.invoice_amount_php)                   as billed_php,
    sum(f.paid_php)                             as collected_php,
    {{ ratio('sum(f.paid_php)', 'sum(f.invoice_amount_php)') }} as collection_rate
from {{ ref('fct_invoice') }} f
join {{ ref('stg_invoice') }} i on i.invoice_id = f.invoice_id
join {{ ref('stg_account') }} x on x.account_id = f.account_id
left join (
    select customer_id, any_value(region_id) as region_id   -- one region per customer (their first active line's)
    from {{ ref('eph_active_lines') }}
    group by 1
) a on a.customer_id = x.customer_id
left join {{ ref('stg_region') }} r on r.region_id = a.region_id
group by 1, 2
