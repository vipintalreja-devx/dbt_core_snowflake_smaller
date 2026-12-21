{{ config(materialized='table', transient=true, copy_grants=true) }}
-- Lines and monthly charges per MVNO partner brand, with the partner's revenue share.
select
    p.partner_brand_id,
    p.brand_name,
    p.operator_type,
    count(s.subscription_id)                    as lines,
    count_if(s.status = 'ACTIVE')               as active_lines,
    sum(s.monthly_charges_php)                  as monthly_charges_php,
    round(sum(s.monthly_charges_php) * p.revenue_share, 2) as partner_share_php,
    array_agg(distinct s.plan_id) within group (order by s.plan_id) as plans
from {{ ref('stg_partner_brand') }} p
left join {{ ref('stg_subscription') }} s on s.partner_brand_id = p.partner_brand_id
group by p.partner_brand_id, p.brand_name, p.operator_type, p.revenue_share
