-- Customers without test accounts' noise: codes cleaned, flags defaulted.
select
    customer_id,
    {{ clean_code('customer_code') }}           as customer_code,
    {{ clean_code('gender') }}                  as gender,
    nvl(is_senior, false)                       as is_senior,
    nvl(has_partner, false)                     as has_partner,
    nvl(has_dependents, false)                  as has_dependents,
    lower(nvl(preferred_language, 'en'))        as preferred_language,
    created_at::date                            as customer_since,
    nvl(is_test_customer, false)                as is_test_customer
from {{ source('core', 'customer') }}
