{{ config(materialized='view', secure=true) }}
-- Customers the retention team calls this week. A secure view: the definition is hidden from readers.
select
    m.customer_id,
    m.churn_risk,
    m.active_lines,
    m.open_balance_php,
    m.open_tickets,
    m.is_dormant,
    case
        when m.churn_risk = 'HIGH' and m.open_tickets > 0 then 1
        when m.churn_risk = 'HIGH' then 2
        when m.is_dormant then 3
        else 4
    end                                         as call_priority
from {{ ref('mart_customer_360') }} m
where m.churn_risk in ('HIGH', 'MEDIUM') or m.is_dormant
