-- SESSION_START is NTZ in UTC; BYTES_* can be null on partial records.
select
    session_id,
    subscription_id,
    cell_id,
    {{ local_date('session_start') }}           as event_date,
    timestampdiff('second', session_start, session_end) as session_sec,
    (zeroifnull(bytes_up) + zeroifnull(bytes_down)) / power(1024, 2) as total_mb,
    upper(rat)                                  as rat,
    nvl(is_roaming, false)                      as is_roaming,
    ingested_at
from {{ source('usage', 'cdr_data') }}
