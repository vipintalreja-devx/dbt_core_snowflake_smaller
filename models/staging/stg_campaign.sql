-- TARGETING_RULES is a VARIANT; only the segment and the offer code are used downstream.
select
    campaign_id,
    campaign_name,
    {{ clean_code('channel') }}                 as channel,
    start_date,
    end_date,
    {{ php('budget_php') }}                     as budget_php,
    targeting_rules:segment::varchar            as target_segment,
    targeting_rules:offer:code::varchar         as offer_code,
    nvl(is_active, false)                       as is_active
from {{ source('marketing', 'campaign') }}
