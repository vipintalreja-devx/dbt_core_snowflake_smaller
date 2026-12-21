{{ config(
    materialized='dynamic_table',
    target_lag='1 hour',
    snowflake_warehouse='ETL_WH'
) }}
-- Lines and monthly charges per plan tier and contract type, refreshed by Snowflake within an hour.
select
    p.plan_tier,
    p.contract_type,
    count(*)                                    as active_lines,
    sum(a.monthly_charges_php)                  as monthly_charges_php,
    round(avg(a.monthly_charges_php), 2)        as avg_charge_php
from {{ ref('eph_active_lines') }} a
join {{ ref('dim_plan') }} p on p.plan_id = a.plan_id
group by 1, 2
