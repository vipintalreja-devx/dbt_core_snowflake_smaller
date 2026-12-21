-- Prepaid top-ups. RECHARGED_AT is NTZ in UTC.
select
    recharge_id,
    subscription_id,
    {{ local_date('recharged_at') }}            as recharge_date,
    {{ clean_code('pack_code') }}               as pack_code,
    try_to_number(regexp_substr(pack_code, '[0-9]+')) as pack_days,
    {{ php('amount') }}                         as amount_php,
    {{ clean_code('channel') }}                 as channel
from {{ source('billing', 'recharge') }}
where amount > 0
