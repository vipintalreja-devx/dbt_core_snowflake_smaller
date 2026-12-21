{{ config(materialized='ephemeral') }}
-- Active lines with their customer, region and tier: shared by several marts, never built on its own.
select
    s.subscription_id,
    s.customer_id,
    s.plan_id,
    s.plan_tier,
    s.monthly_charges_php,
    c.region_id
from {{ ref('int_subscription_enriched') }} s
left join {{ ref('dim_cell_site') }} c on c.cell_id = s.home_cell_id
where s.is_active
