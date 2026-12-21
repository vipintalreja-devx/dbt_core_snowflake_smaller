{{ config(materialized='table') }}
-- Campaign return: recharges from converted lines in the 30 days after the campaign started.
with converted as (
    select r.campaign_id, r.subscription_id, c.start_date
    from {{ ref('stg_campaign_response') }} r
    join {{ ref('stg_campaign') }} c on c.campaign_id = r.campaign_id
    where r.converted
),
spend as (
    select v.campaign_id, sum(f.amount_php) as recharge_php
    from converted v
    join {{ ref('fct_recharge') }} f
      on f.subscription_id = v.subscription_id
     and f.recharge_date between v.start_date and dateadd('day', 30, v.start_date)
    group by 1
)
select
    p.campaign_id,
    p.campaign_name,
    p.budget_php,
    p.converted,
    zeroifnull(s.recharge_php)                  as recharge_php,
    round(div0(zeroifnull(s.recharge_php) - p.budget_php, p.budget_php), 4) as roi
from {{ ref('fct_campaign_performance') }} p
left join spend s on s.campaign_id = p.campaign_id
