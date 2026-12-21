{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite'
) }}
-- Tickets opened per day and category. insert_overwrite replaces the whole table on each run.
select
    opened_date,
    category,
    count(*)                                    as tickets,
    count_if(is_open)                           as still_open,
    round(avg(hours_to_resolve), 1)             as avg_hours_to_resolve,
    approx_percentile(hours_to_resolve, 0.9)    as p90_hours_to_resolve
from {{ ref('fct_ticket') }}
group by 1, 2
