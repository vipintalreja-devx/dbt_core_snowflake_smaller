-- AFFECTED_AREA (a geography) is left out: reporting uses the region only.
select
    incident_id,
    {{ clean_code('severity') }}                as severity,
    region_id,
    {{ to_local('detected_at') }}               as detected_at_local,
    {{ local_date('detected_at') }}             as detected_date,
    {{ minutes_between('detected_at', 'restored_at') }} as minutes_to_restore,
    nvl(root_cause, 'UNKNOWN')                  as root_cause
from {{ source('network', 'outage_incident') }}
