{{ config(
    materialized='incremental',
    unique_key='incident_id',
    incremental_strategy='merge',
    merge_exclude_columns=['first_loaded_at'],
    incremental_predicates=["DBT_INTERNAL_DEST.detected_date >= dateadd('day', -90, current_date())"]
) }}
-- Outages; a restored outage updates in place, first_loaded_at keeps the time it was first seen.
select
    o.incident_id,
    o.severity,
    o.region_id,
    r.region_name,
    o.detected_date,
    o.minutes_to_restore,
    {{ sla_bucket('o.minutes_to_restore', 240) }} as restore_sla,
    o.root_cause,
    current_timestamp()                         as first_loaded_at,
    current_timestamp()                         as last_loaded_at
from {{ ref('stg_outage') }} o
left join {{ ref('stg_region') }} r on r.region_id = o.region_id
where {{ incremental_since('o.detected_date') }}
