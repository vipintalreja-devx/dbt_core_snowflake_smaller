{#- Source timestamps are UTC (TIMESTAMP_TZ or NTZ-as-UTC); reporting uses the business timezone. -#}
{% macro to_local(ts) -%}
    convert_timezone('UTC', '{{ var("local_tz") }}', {{ ts }})::timestamp_ntz
{%- endmacro %}

{% macro local_date(ts) -%}
    to_date({{ to_local(ts) }})
{%- endmacro %}

{#- Incremental window: everything since the latest loaded date, minus the lookback. -#}
{% macro incremental_since(date_col) -%}
    {%- if is_incremental() -%}
        {{ date_col }} >= (select dateadd('day', -{{ var('lookback_days') }}, coalesce(max({{ date_col }}), '{{ var("history_start_date") }}'::date)) from {{ this }})
    {%- else -%}
        {{ date_col }} >= '{{ var("history_start_date") }}'::date
    {%- endif -%}
{%- endmacro %}
