select
    invoice_id,
    account_id,
    billing_month,
    issue_date,
    due_date,
    invoice_amount_php,
    paid_php,
    open_php,
    settlement_status,
    days_past_due,
    case
        when days_past_due = 0 then 'CURRENT'
        when days_past_due <= 30 then '1-30'
        when days_past_due <= 60 then '31-60'
        else '60+'
    end                                         as aging_bucket,
    payment_methods
from {{ ref('int_invoice_payments') }}
