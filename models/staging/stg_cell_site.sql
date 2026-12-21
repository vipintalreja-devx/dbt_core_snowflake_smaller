select
    cell_id,
    initcap(site_name)                          as site_name,
    region_id,
    upper(radio_type)                           as radio_type,
    commissioned_at::date                       as commissioned_date,
    datediff('year', commissioned_at, current_date()) as site_age_years
from {{ source('network', 'cell_site') }}
