# A Snowpark Python model: price bands per plan tier. Convert does not translate Python models (a person ports them).
import snowflake.snowpark.functions as F


def model(dbt, session):
    dbt.config(materialized="table", packages=["snowflake-snowpark-python"])
    plans = dbt.ref("dim_plan")
    return (
        plans.with_column(
            "PRICE_BAND",
            F.when(F.col("BASE_PRICE_PHP") < 500, F.lit("LOW"))
            .when(F.col("BASE_PRICE_PHP") < 1500, F.lit("MID"))
            .otherwise(F.lit("HIGH")),
        )
        .group_by("PLAN_TIER", "PRICE_BAND")
        .agg(F.count("PLAN_ID").alias("PLANS"), F.avg("BASE_PRICE_PHP").alias("AVG_PRICE_PHP"))
    )
