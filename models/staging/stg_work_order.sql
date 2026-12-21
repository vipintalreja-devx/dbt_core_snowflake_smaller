select
    work_order_id,
    ticket_id,
    technician_id,
    {{ clean_code('work_type') }}               as work_type,
    created_at::date                            as created_date,
    {{ minutes_between('created_at', 'dispatched_at') }} as minutes_to_dispatch,
    {{ minutes_between('dispatched_at', 'arrived_at') }}  as minutes_to_arrive,
    {{ minutes_between('created_at', 'completed_at') }}   as minutes_to_complete,
    {{ clean_code('outcome') }}                 as outcome
from {{ source('care', 'work_order') }}
