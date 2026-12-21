{{ config(
    materialized='incremental',
    unique_key=['customer_id', 'month_start'],
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
) }}
-- Usage and spend per customer per month.
with usage_m as (
    select customer_id, date_trunc('month', event_date)::date as month_start,
           sum(voice_minutes) as voice_minutes, sum(data_mb) / 1024 as data_gb, count(distinct event_date) as active_days
    from {{ ref('fct_usage_daily') }}
    where {{ incremental_since('event_date') }}
    group by 1, 2
),
recharge_m as (
    select customer_id, date_trunc('month', recharge_date)::date as month_start, sum(amount_php) as recharge_php
    from {{ ref('fct_recharge') }}
    group by 1, 2
)
select
    u.customer_id,
    u.month_start,
    u.voice_minutes,
    round(u.data_gb, 2)                         as data_gb,
    u.active_days,
    zeroifnull(r.recharge_php)                  as recharge_php,
    lag(u.data_gb) over (partition by u.customer_id order by u.month_start) as prev_data_gb
from usage_m u
left join recharge_m r on r.customer_id = u.customer_id and r.month_start = u.month_start
