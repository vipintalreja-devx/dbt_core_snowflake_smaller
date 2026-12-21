{#- Text normalisation shared by the staging models. -#}
{% macro clean_code(col) -%}
    nullif(upper(trim({{ col }})), '')
{%- endmacro %}

{#- Philippine MSISDN to the 63XXXXXXXXXX form; anything else is kept as given. -#}
{% macro normalize_msisdn(col) -%}
    case
        when regexp_like({{ col }}, '^09[0-9]{9}$') then '63' || substr({{ col }}, 2)
        when regexp_like({{ col }}, '^\\+63[0-9]{10}$') then substr({{ col }}, 2)
        else {{ col }}
    end
{%- endmacro %}
