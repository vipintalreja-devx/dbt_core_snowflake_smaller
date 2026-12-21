select
    c.cell_id,
    c.site_name,
    c.radio_type,
    c.commissioned_date,
    c.site_age_years,
    r.region_id,
    r.region_name,
    r.city
from {{ ref('stg_cell_site') }} c
left join {{ ref('stg_region') }} r on r.region_id = c.region_id
