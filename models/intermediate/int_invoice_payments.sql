-- Each invoice with what was paid against it and when it was settled.
with paid as (
    select
        invoice_id,
        sum(amount_php)                         as paid_php,
        max(paid_date)                          as last_paid_date,
        listagg(distinct payment_method, ',') within group (order by payment_method) as payment_methods
    from {{ ref('stg_payment') }}
    group by 1
)
select
    i.invoice_id,
    i.account_id,
    i.billing_month,
    i.issue_date,
    i.due_date,
    i.invoice_amount_php,
    zeroifnull(p.paid_php)                      as paid_php,
    i.invoice_amount_php - zeroifnull(p.paid_php) as open_php,
    p.last_paid_date,
    p.payment_methods,
    case
        when zeroifnull(p.paid_php) >= i.invoice_amount_php
            then iff(p.last_paid_date <= i.due_date, 'PAID_ON_TIME', 'PAID_LATE')
        when i.due_date < current_date() then 'OVERDUE'
        else 'OPEN'
    end                                         as settlement_status,
    greatest(datediff('day', i.due_date, nvl(p.last_paid_date, current_date())), 0) as days_past_due
from {{ ref('stg_invoice') }} i
left join paid p on p.invoice_id = i.invoice_id
