-- Current state of every line; soft-deleted lines are dropped here.
select
    subscription_id,
    account_id,
    {{ clean_code('plan_id') }}                 as plan_id,
    {{ normalize_msisdn('msisdn') }}            as msisdn,
    {{ clean_code('status') }}                  as status,
    {{ to_local('activated_at') }}              as activated_at_local,
    {{ local_date('activated_at') }}            as activation_date,
    deactivated_at                              as deactivation_date,
    internet_service,
    monthly_charges::number(18, 2)              as monthly_charges_php,
    total_charges::number(18, 2)                as total_charges_php,
    tenure_months,
    home_cell_id,
    partner_brand_id
from {{ source('core', 'subscription') }}
where not nvl(is_deleted, false)
