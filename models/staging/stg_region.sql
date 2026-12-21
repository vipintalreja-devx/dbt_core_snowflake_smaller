select
    region_id,
    initcap(region_name)                        as region_name,
    initcap(city)                               as city,
    upper(country_code)                         as country_code
from {{ source('ref', 'geo_region') }}
