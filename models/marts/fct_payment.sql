{{ config(
    materialized='incremental',
    unique_key='payment_id',
    incremental_strategy='merge',
    merge_update_columns=['amount_php', 'payment_method', 'paid_date'],
    incremental_predicates=["DBT_INTERNAL_DEST.paid_date >= dateadd('day', -30, current_date())"]
) }}
-- Payments; a corrected payment updates only its amount, method and date, and the merge scans only the last 30 days
-- of the target (incremental_predicates).
select
    p.payment_id,
    p.account_id,
    a.customer_id,
    p.invoice_id,
    p.paid_date,
    p.amount_php,
    p.payment_method
from {{ ref('stg_payment') }} p
join {{ ref('stg_account') }} a on a.account_id = p.account_id
where {{ incremental_since('p.paid_date') }}
