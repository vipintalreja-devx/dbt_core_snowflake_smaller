select
    campaign_id,
    subscription_id,
    {{ local_date('sent_at') }}                 as sent_date,
    opened_at is not null                       as was_opened,
    nvl(converted, false)                       as converted,
    {{ minutes_between('sent_at', 'opened_at') }} as minutes_to_open
from {{ source('marketing', 'campaign_response') }}
