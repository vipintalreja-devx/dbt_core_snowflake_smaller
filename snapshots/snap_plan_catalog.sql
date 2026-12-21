{% snapshot snap_plan_catalog %}
{{ config(
    unique_key='plan_id',
    strategy='check',
    check_cols=['plan_name', 'contract_type', 'base_price', 'effective_to']
) }}
-- Price-book history: every tariff change is kept.
select plan_id, plan_name, contract_type, base_price, effective_from, effective_to
from {{ source('ref', 'plan_catalog') }}
qualify row_number() over (partition by plan_id order by effective_from desc) = 1
{% endsnapshot %}
