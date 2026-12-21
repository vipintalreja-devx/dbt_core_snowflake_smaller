select
    account_id,
    customer_id,
    {{ clean_code('payment_method') }}          as payment_method,
    iff(paperless_billing, 'Y', 'N')            as paperless_flag,
    billing_cycle_day,
    created_at::date                            as account_opened_date
from {{ source('core', 'account') }}
