-- A campaign cannot convert more lines than it reached.
select campaign_id, sent, converted
from {{ ref('fct_campaign_performance') }}
where converted > sent
