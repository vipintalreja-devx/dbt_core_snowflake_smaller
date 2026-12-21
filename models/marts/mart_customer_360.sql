-- One row per customer: lines, last 30 days of usage, billing health and open tickets.
with usage_30d as (
    select
        customer_id,
        sum(voice_minutes)                      as voice_minutes_30d,
        sum(data_mb) / 1024                     as data_gb_30d,
        max(event_date)                         as last_usage_date
    from {{ ref('fct_usage_daily') }}
    where event_date >= dateadd('day', -30, current_date())
    group by 1
),
billing as (
    select
        a.customer_id,
        sum(f.open_php)                         as open_balance_php,
        max(f.days_past_due)                    as max_days_past_due
    from {{ ref('fct_invoice') }} f
    join {{ ref('stg_account') }} a on a.account_id = f.account_id
    group by 1
),
tickets as (
    select
        s.customer_id,
        count_if(t.status not in ('RESOLVED', 'CLOSED')) as open_tickets,
        avg(t.hours_to_resolve)                 as avg_hours_to_resolve
    from {{ ref('stg_ticket') }} t
    join {{ ref('int_subscription_enriched') }} s on s.subscription_id = t.subscription_id
    group by 1
)
select
    c.customer_key,
    c.customer_id,
    c.active_lines,
    c.tenure_months,
    zeroifnull(u.voice_minutes_30d)             as voice_minutes_30d,
    round(zeroifnull(u.data_gb_30d), 2)         as data_gb_30d,
    u.last_usage_date,
    iff(u.last_usage_date is null
        or datediff('day', u.last_usage_date, current_date()) > {{ var('dormant_after_days') }},
        true, false)                            as is_dormant,
    zeroifnull(b.open_balance_php)              as open_balance_php,
    zeroifnull(b.max_days_past_due)             as max_days_past_due,
    zeroifnull(t.open_tickets)                  as open_tickets,
    round(t.avg_hours_to_resolve, 1)            as avg_hours_to_resolve,
    case
        when zeroifnull(b.max_days_past_due) > 60 then 'HIGH'
        when zeroifnull(t.open_tickets) >= 3 or zeroifnull(b.max_days_past_due) > 30 then 'MEDIUM'
        else 'LOW'
    end                                         as churn_risk
from {{ ref('dim_customer') }} c
left join usage_30d u on u.customer_id = c.customer_id
left join billing b on b.customer_id = c.customer_id
left join tickets t on t.customer_id = c.customer_id
