select
    p.plan_id,
    p.plan_name,
    p.contract_type,
    nvl(t.tier, 'STANDARD')                     as plan_tier,
    nvl(t.min_commitment_months, 0)             as min_commitment_months,
    p.base_price_php,
    p.data_cap_gb,
    p.is_unlimited,
    p.effective_from
from {{ ref('stg_plan') }} p
left join {{ ref('plan_tier_map') }} t on t.contract_type = p.contract_type
