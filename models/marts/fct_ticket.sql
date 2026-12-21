{{ config(
    materialized='incremental',
    unique_key='ticket_id',
    incremental_strategy='delete+insert',
    on_schema_change='append_new_columns'
) }}
-- Tickets with their line and customer; re-loaded for the lookback window (status changes).
select
    t.ticket_id,
    t.subscription_id,
    s.customer_id,
    t.opened_date,
    t.channel,
    t.category,
    t.priority,
    t.status,
    t.hours_to_resolve,
    iff(t.status in ('RESOLVED', 'CLOSED'), false, true) as is_open
from {{ ref('stg_ticket') }} t
left join {{ ref('int_subscription_enriched') }} s on s.subscription_id = t.subscription_id
where {{ incremental_since('t.opened_date') }}
