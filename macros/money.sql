{#- Amounts are stored as NUMBER; reports use 2 decimals, and a ratio never divides by zero. -#}
{% macro php(col) -%}
    round(zeroifnull({{ col }}), 2)::number(18, 2)
{%- endmacro %}

{% macro ratio(numerator, denominator, scale=4) -%}
    round(div0({{ numerator }}, {{ denominator }}), {{ scale }})
{%- endmacro %}
