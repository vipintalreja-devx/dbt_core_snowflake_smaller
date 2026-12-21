select
    ticket_id,
    subscription_id,
    {{ to_local('opened_at') }}                 as opened_at_local,
    {{ local_date('opened_at') }}               as opened_date,
    {{ clean_code('channel') }}                 as channel,
    {{ clean_code('category') }}                as category,
    {{ clean_code('priority') }}                as priority,
    {{ clean_code('status') }}                  as status,
    iff(resolved_at is null, null,
        datediff('hour', opened_at, resolved_at)) as hours_to_resolve
from {{ source('care', 'ticket') }}
