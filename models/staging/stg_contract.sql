select
    contract_id,
    subscription_id,
    {{ clean_code('contract_type') }}           as contract_type,
    start_date,
    end_date,
    nvl(auto_renew, false)                      as auto_renew,
    terminated_on,
    nullif(trim(termination_reason), '')        as termination_reason,
    datediff('month', start_date, nvl(terminated_on, end_date)) as term_months
from {{ source('core', 'contract') }}
