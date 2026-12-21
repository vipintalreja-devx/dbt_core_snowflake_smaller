{{ config(materialized='table') }}
-- Calendar from the history start to one year ahead (dbt_utils.date_spine).
with days as (
    {{ dbt_utils.date_spine(
        datepart='day',
        start_date="'" ~ var('history_start_date') ~ "'::date",
        end_date="dateadd('year', 1, current_date())"
    ) }}
)
select
    date_day::date                              as date_day,
    year(date_day)                              as year,
    quarter(date_day)                           as quarter,
    month(date_day)                             as month,
    monthname(date_day)                         as month_name,
    weekofyear(date_day)                        as week_of_year,
    dayofweekiso(date_day)                      as day_of_week,
    iff(dayofweekiso(date_day) >= 6, true, false) as is_weekend,
    date_trunc('month', date_day)::date         as month_start,
    last_day(date_day)                          as month_end
from days
