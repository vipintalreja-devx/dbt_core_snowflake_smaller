-- Billed vs collected per month, with month-over-month growth.
with monthly as (
    select
        billing_month,
        count(*)                                as invoices,
        sum(invoice_amount_php)                 as billed_php,
        sum(paid_php)                           as collected_php,
        count_if(settlement_status = 'OVERDUE') as overdue_invoices
    from {{ ref('fct_invoice') }}
    group by 1
)
select
    billing_month,
    invoices,
    billed_php,
    collected_php,
    {{ ratio('collected_php', 'billed_php') }}  as collection_rate,
    overdue_invoices,
    lag(billed_php) over (order by billing_month) as prev_billed_php,
    {{ ratio('billed_php - lag(billed_php) over (order by billing_month)', 'lag(billed_php) over (order by billing_month)') }} as billed_mom_growth
from monthly
