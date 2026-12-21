{#- Run audit kept in <target.schema>_AUDIT.DBT_RUN_LOG. Used by the project hooks. -#}
{% macro audit_relation() -%}
    {{ target.database }}.{{ target.schema }}_AUDIT.DBT_RUN_LOG
{%- endmacro %}

{% macro audit_create_table() %}
    create schema if not exists {{ target.database }}.{{ target.schema }}_AUDIT;
    create table if not exists {{ audit_relation() }} (
        invocation_id varchar,
        event         varchar,
        node_id       varchar,
        status        varchar,
        rows_affected number,
        execution_s   float,
        logged_at     timestamp_ntz
    );
{% endmacro %}

{% macro audit_run_started() %}
    insert into {{ audit_relation() }} (invocation_id, event, logged_at)
    values ('{{ invocation_id }}', 'run_started', sysdate());
{% endmacro %}

{% macro audit_model_built() %}
    insert into {{ audit_relation() }} (invocation_id, event, node_id, logged_at)
    values ('{{ invocation_id }}', 'model_built', '{{ this }}', sysdate());
{% endmacro %}

{% macro audit_run_results(results) %}
    {%- if execute and results | length > 0 -%}
    insert into {{ audit_relation() }} (invocation_id, event, node_id, status, rows_affected, execution_s, logged_at)
    values
    {%- for r in results %}
        ('{{ invocation_id }}', 'node_finished', '{{ r.node.unique_id }}', '{{ r.status }}',
         {{ r.adapter_response.get('rows_affected', 'null') if r.adapter_response else 'null' }},
         {{ r.execution_time | round(3) }}, sysdate()){{ "," if not loop.last }}
    {%- endfor %};
    {%- else -%}
    select 1
    {%- endif -%}
{% endmacro %}
