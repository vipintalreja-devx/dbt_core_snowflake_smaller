{{ config(materialized='view') }}
-- Weekly usage per plan tier: a view, always current, cheap to keep.
select
    date_trunc('week', event_date)::date        as week_start,
    plan_tier,
    count(distinct subscription_id)             as active_lines,
    sum(voice_minutes)                          as voice_minutes,
    round(sum(data_mb) / 1024, 2)               as data_gb,
    round(avg(data_mb), 2)                      as avg_daily_mb
from {{ ref('fct_usage_daily') }}
group by 1, 2
