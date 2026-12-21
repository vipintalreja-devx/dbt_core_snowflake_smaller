{{ config(
    materialized='incremental',
    unique_key=['subscription_id', 'event_date'],
    incremental_strategy='merge'
) }}
-- Voice and data usage per line per day. Re-processes the last lookback_days on every run.
{%- set call_types = ['ONNET', 'OFFNET', 'INTL'] %}
with voice as (
    select
        subscription_id,
        event_date,
        count(*)                                as calls,
        sum(billed_minutes)                     as voice_minutes,
        {%- for t in call_types %}
        sum(iff(call_type = '{{ t }}', billed_minutes, 0)) as {{ t | lower }}_minutes,
        {%- endfor %}
        sum(charge_php)                         as voice_charge_php,
        boolor_agg(is_roaming)                  as roamed_voice
    from {{ ref('stg_cdr_voice') }}
    where {{ incremental_since('event_date') }}
    group by 1, 2
),
data as (
    select
        subscription_id,
        event_date,
        count(*)                                as sessions,
        sum(total_mb)                           as data_mb,
        boolor_agg(is_roaming)                  as roamed_data
    from {{ ref('stg_cdr_data') }}
    where {{ incremental_since('event_date') }}
    group by 1, 2
)
select
    coalesce(v.subscription_id, d.subscription_id) as subscription_id,
    coalesce(v.event_date, d.event_date)        as event_date,
    zeroifnull(v.calls)                         as calls,
    zeroifnull(v.voice_minutes)                 as voice_minutes,
    {%- for t in call_types %}
    zeroifnull(v.{{ t | lower }}_minutes)       as {{ t | lower }}_minutes,
    {%- endfor %}
    zeroifnull(v.voice_charge_php)              as voice_charge_php,
    zeroifnull(d.sessions)                      as data_sessions,
    round(zeroifnull(d.data_mb), 2)             as data_mb,
    nvl(v.roamed_voice, false) or nvl(d.roamed_data, false) as roamed
from voice v
full outer join data d
    on d.subscription_id = v.subscription_id
   and d.event_date = v.event_date
