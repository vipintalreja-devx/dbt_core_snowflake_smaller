{{ config(materialized='table', contract={'enforced': true}) }}
-- Partner dimension with an enforced contract: the build fails if a column or type drifts.
select
    partner_brand_id::number(38, 0)             as partner_brand_id,
    brand_name::varchar                         as brand_name,
    operator_type::varchar                      as operator_type,
    contract_start::date                        as contract_start,
    revenue_share::number(9, 4)                 as revenue_share,
    is_active::boolean                          as is_active
from {{ ref('stg_partner_brand') }}
