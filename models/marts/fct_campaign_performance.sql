select
    c.campaign_id,
    c.campaign_name,
    c.channel,
    c.target_segment,
    c.offer_code,
    c.start_date,
    c.end_date,
    c.budget_php,
    zeroifnull(x.sent)                          as sent,
    zeroifnull(x.opened)                        as opened,
    zeroifnull(x.converted)                     as converted,
    {{ ratio('x.opened', 'x.sent') }}           as open_rate,
    {{ ratio('x.converted', 'x.sent') }}        as conversion_rate,
    round(div0(c.budget_php, nullifzero(x.converted)), 2) as cost_per_conversion_php,
    x.median_minutes_to_open
from {{ ref('stg_campaign') }} c
left join {{ ref('int_campaign_conversions') }} x on x.campaign_id = c.campaign_id
