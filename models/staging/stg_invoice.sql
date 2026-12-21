select
    invoice_id,
    account_id,
    date_trunc('month', billing_month)::date    as billing_month,
    issue_date,
    due_date,
    {{ php('total_amount') }}                   as invoice_amount_php,
    upper(currency_code)                        as currency_code,
    {{ clean_code('invoice_status') }}          as invoice_status,
    datediff('day', issue_date, due_date)       as payment_terms_days
from {{ source('billing', 'invoice') }}
