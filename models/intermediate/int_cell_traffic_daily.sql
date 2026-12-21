{{ config(materialized='ephemeral') }}
-- Voice minutes and data per cell per day (inlined into the models that use it).
with voice as (
    select cell_id, event_date, sum(billed_minutes) as voice_minutes, count(distinct subscription_id) as voice_users
    from {{ ref('stg_cdr_voice') }}
    group by 1, 2
),
data as (
    select cell_id, event_date, sum(total_mb) as data_mb, count(distinct subscription_id) as data_users
    from {{ ref('stg_cdr_data') }}
    group by 1, 2
)
select
    coalesce(v.cell_id, d.cell_id)              as cell_id,
    coalesce(v.event_date, d.event_date)        as event_date,
    zeroifnull(v.voice_minutes)                 as voice_minutes,
    round(zeroifnull(d.data_mb), 2)             as data_mb,
    greatest(zeroifnull(v.voice_users), zeroifnull(d.data_users)) as active_users
from voice v
full outer join data d on d.cell_id = v.cell_id and d.event_date = v.event_date
