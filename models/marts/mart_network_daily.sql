{{ config(
    materialized='incremental',
    unique_key=['region_id', 'event_date'],
    incremental_strategy='merge'
) }}
-- Traffic and outages per region per day, for the network operations dashboard.
with traffic as (
    select
        s.region_id,
        t.event_date,
        count(distinct t.cell_id)               as active_cells,
        sum(t.voice_minutes)                    as voice_minutes,
        sum(t.data_mb) / 1024                   as data_gb,
        sum(t.active_users)                     as active_users
    from {{ ref('int_cell_traffic_daily') }} t
    join {{ ref('dim_cell_site') }} s on s.cell_id = t.cell_id
    where {{ incremental_since('t.event_date') }}
    group by 1, 2
),
outages as (
    select
        region_id,
        detected_date                           as event_date,
        count(*)                                as outages,
        count_if(severity = 'CRITICAL')         as critical_outages,
        sum(minutes_to_restore)                 as outage_minutes
    from {{ ref('stg_outage') }}
    group by 1, 2
)
select
    t.region_id,
    t.event_date,
    t.active_cells,
    t.voice_minutes,
    round(t.data_gb, 2)                         as data_gb,
    t.active_users,
    zeroifnull(o.outages)                       as outages,
    zeroifnull(o.critical_outages)              as critical_outages,
    zeroifnull(o.outage_minutes)                as outage_minutes,
    round(ratio_to_report(t.data_gb) over (partition by t.event_date), 4) as share_of_daily_data
from traffic t
left join outages o on o.region_id = t.region_id and o.event_date = t.event_date
