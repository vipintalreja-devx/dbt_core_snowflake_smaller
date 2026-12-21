select
    r.campaign_id,
    count(*)                                    as sent,
    count_if(r.was_opened)                      as opened,
    count_if(r.converted)                       as converted,
    median(r.minutes_to_open)                   as median_minutes_to_open
from {{ ref('stg_campaign_response') }} r
group by 1
