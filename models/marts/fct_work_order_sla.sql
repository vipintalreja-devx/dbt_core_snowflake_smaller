-- Field work against SLA: dispatch within 60 minutes, completion within 8 hours.
select
    w.work_order_id,
    w.ticket_id,
    t.subscription_id,
    w.technician_id,
    w.work_type,
    w.created_date,
    w.minutes_to_dispatch,
    w.minutes_to_complete,
    {{ sla_bucket('w.minutes_to_dispatch', 60) }}  as dispatch_sla,
    {{ sla_bucket('w.minutes_to_complete', 480) }} as completion_sla,
    w.outcome,
    t.priority                                  as ticket_priority
from {{ ref('stg_work_order') }} w
left join {{ ref('stg_ticket') }} t on t.ticket_id = w.ticket_id
