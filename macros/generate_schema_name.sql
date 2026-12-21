{#- Every node writes <target.schema>_<custom>: DBT_TELCO_LITE + marts -> DBT_TELCO_LITE_MARTS. -#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ target.schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
