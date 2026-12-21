# telco_lite: a small Snowflake dbt project

A compact version of the telco project: 36 models instead of about 250. It reads the same bronze
source tables (`TELCO_PROD_XL_V2`: CORE, REF, BILLING, USAGE, CARE, NETWORK, MARKETING, PARTNER) and has three layers,
three snapshots, a seed, macros and hooks. It is meant for demos and for testing the Snowflake
dbt to BigQuery conversion flow end to end.

## Layers

| Layer | Schema | Materialization | Models |
|---|---|---|---|
| staging | `DBT_TELCO_LITE_STAGING` | view | `stg_customer`, `stg_account`, `stg_subscription`, `stg_plan`, `stg_region`, `stg_invoice`, `stg_payment`, `stg_cdr_voice`, `stg_cdr_data`, `stg_ticket`, `stg_cell_site`, `stg_outage`, `stg_campaign`, `stg_campaign_response`, `stg_recharge`, `stg_contract`, `stg_work_order`, `stg_partner_brand` |
| intermediate | `DBT_TELCO_LITE_STAGING` | view / incremental / ephemeral | `int_subscription_enriched`, `int_usage_daily` (merge), `int_invoice_payments`, `int_cell_traffic_daily` (ephemeral), `int_campaign_conversions`, `int_contract_status` |
| marts | `DBT_TELCO_LITE_MARTS` | table / incremental | `dim_customer`, `dim_plan`, `fct_usage_daily` (delete+insert), `fct_invoice`, `agg_revenue_monthly`, `mart_customer_360`, `dim_cell_site`, `fct_recharge` (append), `fct_campaign_performance`, `fct_work_order_sla`, `mart_network_daily` (merge), `agg_partner_lines` |
| snapshots | `DBT_TELCO_LITE_SNAPSHOTS` | snapshot (check) | `snap_plan_catalog`, `snap_subscription_status`, `snap_contract` |
| seed | `DBT_TELCO_LITE_STAGING` | seed | `plan_tier_map` |

## Macros and hooks

- `generate_schema_name`: `<target.schema>_<custom>` naming.
- `time.sql`: `to_local`, `local_date` (CONVERT_TIMEZONE to Asia/Manila), `incremental_since` (lookback window).
- `money.sql`: `php` (2-decimal amounts), `ratio` (DIV0).
- `clean.sql`: `clean_code`, `normalize_msisdn` (REGEXP_LIKE).
- `sla.sql`: `minutes_between` (TIMESTAMPDIFF), `sla_bucket`.
- `audit.sql`: run audit table `<target.schema>_AUDIT.DBT_RUN_LOG`.
  - `on-run-start` creates it and logs the run.
  - Every mart has a `post-hook` that logs itself.
  - `on-run-end` logs each node's result.
- `test_non_negative`: a custom generic test.

## Snowflake features used

These are the constructs a conversion to BigQuery has to handle, kept at easy to medium level:
`IFF`, `NVL`, `ZEROIFNULL`, `DIV0`, `QUALIFY`, `::` casts, VARIANT paths (`attributes:data_cap_gb::number`),
`DATEADD` / `DATEDIFF` / `TIMESTAMPDIFF`, `CONVERT_TIMEZONE`, `COUNT_IF`, `BOOLOR_AGG`,
`LISTAGG ... WITHIN GROUP`, `ARRAY_AGG ... WITHIN GROUP`, `RATIO_TO_REPORT`, `MEDIAN`, `TRY_TO_NUMBER`, `REGEXP_SUBSTR`, `NULLIFZERO`, `DAYNAME` / `DAYOFWEEKISO`, `REGEXP_LIKE`, `CREATE SCHEMA/TABLE IF NOT EXISTS`
in hooks, Jinja loops, `is_incremental()`, and the `dbt_utils` package.

## Run

```bash
cp profiles.example.yml ~/.dbt/profiles.yml   # fill in your account
dbt deps
dbt build            # seeds, models, snapshots and tests in order
```

The source tables are read only. Everything is written to `DBT_TELCO_LITE_*` schemas.
