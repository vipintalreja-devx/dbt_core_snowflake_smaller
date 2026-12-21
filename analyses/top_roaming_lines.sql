-- Ad hoc: lines that roamed most days in the last 90 days.
select subscription_id, count_if(roamed) as roaming_days
from {{ ref('fct_usage_daily') }}
where event_date >= dateadd('day', -90, current_date())
group by 1
order by roaming_days desc
limit 50
