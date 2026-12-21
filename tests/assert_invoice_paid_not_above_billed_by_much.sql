-- An invoice should never be over-paid by more than 1 PHP (rounding); more means a duplicate payment.
select invoice_id, invoice_amount_php, paid_php
from {{ ref('fct_invoice') }}
where paid_php - invoice_amount_php > 1
