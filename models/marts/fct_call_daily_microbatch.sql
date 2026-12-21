{{ config(
    materialized='incremental',
    incremental_strategy='microbatch',
    event_time='event_date',
    batch_size='day',
    begin='2024-01-01',
    lookback=2
) }}
-- Calls per line per day, built one day (batch) at a time; dbt filters stg_cdr_voice by its event_time per batch.
select
    subscription_id,
    event_date,
    count(*)                                    as calls,
    sum(billed_minutes)                         as billed_minutes,
    count_if(is_roaming)                        as roaming_calls,
    sum(charge_php)                             as charge_php
from {{ ref('stg_cdr_voice') }}
group by 1, 2
