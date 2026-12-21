{{ config(
    materialized='incremental',
    incremental_strategy='append',
    unique_key='recharge_id'
) }}
-- Append-only: a recharge never changes once loaded.
select
    r.recharge_id,
    r.subscription_id,
    s.customer_id,
    r.recharge_date,
    r.pack_code,
    r.pack_days,
    r.amount_php,
    r.channel,
    s.plan_tier
from {{ ref('stg_recharge') }} r
join {{ ref('int_subscription_enriched') }} s on s.subscription_id = r.subscription_id
{% if is_incremental() %}
where r.recharge_id > (select coalesce(max(recharge_id), 0) from {{ this }})
{% endif %}
