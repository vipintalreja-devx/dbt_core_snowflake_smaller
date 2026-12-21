-- One row per payment; a replayed payment (same id) keeps its latest copy.
select
    payment_id,
    account_id,
    invoice_id,
    {{ to_local('paid_at') }}                   as paid_at_local,
    {{ local_date('paid_at') }}                 as paid_date,
    {{ php('amount') }}                         as amount_php,
    {{ clean_code('payment_method') }}          as payment_method
from {{ source('billing', 'payment') }}
qualify row_number() over (partition by payment_id order by paid_at desc) = 1
