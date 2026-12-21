-- Latest version of each plan. ATTRIBUTES is a VARIANT with optional keys.
select
    {{ clean_code('plan_id') }}                 as plan_id,
    plan_name,
    {{ clean_code('contract_type') }}           as contract_type,
    internet_service,
    base_price::number(18, 2)                   as base_price_php,
    effective_from,
    effective_to,
    attributes:data_cap_gb::number              as data_cap_gb,
    nvl(attributes:is_unlimited::boolean, false) as is_unlimited
from {{ source('ref', 'plan_catalog') }}
qualify row_number() over (partition by plan_id order by effective_from desc) = 1
