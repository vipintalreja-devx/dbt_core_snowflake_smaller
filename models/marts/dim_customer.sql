-- One row per customer with their line counts and tenure.
with lines as (
    select
        customer_id,
        count(*)                                as total_lines,
        count_if(is_active)                     as active_lines,
        min(activation_date)                    as first_activation_date
    from {{ ref('int_subscription_enriched') }}
    group by 1
)
select
    {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }} as customer_key,
    c.customer_id,
    c.customer_code,
    c.gender,
    c.is_senior,
    c.preferred_language,
    c.customer_since,
    zeroifnull(l.total_lines)                   as total_lines,
    zeroifnull(l.active_lines)                  as active_lines,
    l.first_activation_date,
    datediff('month', c.customer_since, current_date()) as tenure_months
from {{ ref('stg_customer') }} c
left join lines l on l.customer_id = c.customer_id
where not c.is_test_customer
