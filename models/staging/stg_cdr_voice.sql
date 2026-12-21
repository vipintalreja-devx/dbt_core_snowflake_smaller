{{ config(event_time='event_date') }}
select
    call_id,
    subscription_id,
    cell_id,
    {{ local_date('call_start') }}              as event_date,
    duration_sec,
    ceil(duration_sec / 60)                     as billed_minutes,
    nvl(is_roaming, false)                      as is_roaming,
    {{ clean_code('call_type') }}               as call_type,
    {{ php('charge_php') }}                     as charge_php,
    ingested_at
from {{ source('usage', 'cdr_voice') }}
where duration_sec >= 0
