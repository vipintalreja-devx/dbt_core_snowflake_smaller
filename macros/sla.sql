{#- Minutes between two timestamps (null when either is missing). -#}
{% macro minutes_between(start_ts, end_ts) -%}
    iff({{ start_ts }} is null or {{ end_ts }} is null, null, timestampdiff('minute', {{ start_ts }}, {{ end_ts }}))
{%- endmacro %}

{#- Bucket a duration in minutes against an SLA target. -#}
{% macro sla_bucket(minutes, target_minutes) -%}
    case
        when {{ minutes }} is null then 'OPEN'
        when {{ minutes }} <= {{ target_minutes }} then 'MET'
        when {{ minutes }} <= {{ target_minutes }} * 2 then 'LATE'
        else 'BREACHED'
    end
{%- endmacro %}
