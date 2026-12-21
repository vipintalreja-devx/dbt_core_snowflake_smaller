-- The current contract of each line and whether it is up for renewal in the next 60 days.
select
    subscription_id,
    contract_id,
    contract_type,
    start_date,
    end_date,
    auto_renew,
    terminated_on,
    case
        when terminated_on is not null then 'TERMINATED'
        when end_date < current_date() then 'EXPIRED'
        when end_date <= dateadd('day', 60, current_date()) and not auto_renew then 'UP_FOR_RENEWAL'
        else 'ACTIVE'
    end                                         as contract_status
from {{ ref('stg_contract') }}
qualify row_number() over (partition by subscription_id order by start_date desc, contract_id desc) = 1
