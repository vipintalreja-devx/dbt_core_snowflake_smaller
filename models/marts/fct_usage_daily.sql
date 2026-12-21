{{ config(
    materialized='incremental',
    unique_key=['subscription_id', 'event_date'],
    incremental_strategy='delete+insert',
    cluster_by=['event_date']
) }}
-- Daily usage per line with its plan tier, for the usage dashboards.
select
    u.subscription_id,
    u.event_date,
    s.customer_id,
    s.plan_id,
    s.plan_tier,
    u.calls,
    u.voice_minutes,
    u.onnet_minutes,
    u.offnet_minutes,
    u.intl_minutes,
    u.data_sessions,
    u.data_mb,
    u.voice_charge_php,
    u.roamed,
    dayname(u.event_date)                       as day_name,
    iff(dayofweekiso(u.event_date) >= 6, true, false) as is_weekend
from {{ ref('int_usage_daily') }} u
join {{ ref('int_subscription_enriched') }} s on s.subscription_id = u.subscription_id
where {{ incremental_since('u.event_date') }}
