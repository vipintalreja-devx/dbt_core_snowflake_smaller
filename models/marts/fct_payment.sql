{{ config(
    materialized='incremental',
    unique_key='payment_id',
    incremental_strategy='merge',
    merge_update_columns=['amount_php', 'payment_method', 'paid_date']
) }}
-- Payments; a corrected payment updates only its amount, method and date.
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
