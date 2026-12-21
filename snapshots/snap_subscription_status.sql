{% snapshot snap_subscription_status %}
{{ config(
    unique_key='subscription_id',
    strategy='check',
    check_cols=['status', 'plan_id', 'monthly_charges_php'],
    invalidate_hard_deletes=true
) }}
-- Status and plan history of every line (SCD2), built from the cleaned staging view.
select subscription_id, account_id, plan_id, status, monthly_charges_php, deactivation_date
from {{ ref('stg_subscription') }}
{% endsnapshot %}
