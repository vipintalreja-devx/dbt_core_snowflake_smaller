-- One row per line with its account, customer, plan and tier.
select
    s.subscription_id,
    s.account_id,
    a.customer_id,
    s.msisdn,
    s.status,
    s.activation_date,
    s.deactivation_date,
    s.plan_id,
    p.plan_name,
    p.contract_type,
    nvl(t.tier, 'STANDARD')                     as plan_tier,
    s.monthly_charges_php,
    s.tenure_months,
    s.home_cell_id,
    iff(s.status = 'ACTIVE' and s.deactivation_date is null, true, false) as is_active
from {{ ref('stg_subscription') }} s
join {{ ref('stg_account') }} a on a.account_id = s.account_id
left join {{ ref('stg_plan') }} p on p.plan_id = s.plan_id
left join {{ ref('plan_tier_map') }} t on t.contract_type = p.contract_type
