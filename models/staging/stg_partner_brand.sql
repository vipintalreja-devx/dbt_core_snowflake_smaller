select
    partner_brand_id,
    brand_name,
    {{ clean_code('operator_type') }}           as operator_type,
    contract_start,
    revenue_share_pct / 100                     as revenue_share,
    nvl(is_active, false)                       as is_active
from {{ source('partner', 'partner_brand') }}
