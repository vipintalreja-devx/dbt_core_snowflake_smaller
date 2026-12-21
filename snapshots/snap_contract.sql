{% snapshot snap_contract %}
{{ config(
    unique_key='contract_id',
    strategy='check',
    check_cols=['contract_type', 'end_date', 'auto_renew', 'terminated_on']
) }}
-- Contract changes over time (renewals, early terminations).
select contract_id, subscription_id, contract_type, start_date, end_date, auto_renew, terminated_on, termination_reason
from {{ source('core', 'contract') }}
{% endsnapshot %}
