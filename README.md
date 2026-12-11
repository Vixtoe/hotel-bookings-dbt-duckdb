# Hotel Bookings: dbt Core + DuckDB

![dbt](https://img.shields.io/badge/dbt-Core-FF694B?logo=dbt&logoColor=white)
![DuckDB](https://img.shields.io/badge/DuckDB-SQL-FFF000?logo=duckdb&logoColor=black)
![Snowflake](https://img.shields.io/badge/Snowflake-Query-29B5E8?logo=snowflake&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.13-3776AB?logo=python&logoColor=white)
![dbt Build CI](https://github.com/Vixtoe/hotel-bookings-dbt-duckdb/actions/workflows/dbt_ci.yml/badge.svg)

An analytics engineering project that transforms the Kaggle *Hotel Booking Demand* dataset into analysis-ready marts using **dbt Core** and **DuckDB**. The pipeline runs locally with no cloud account, and the monthly mart is also reproduced in Snowflake.

## Pipeline

| Layer | Object | Grain |
|---|---|---|
| Source | `raw/hotel_bookings.csv` (read via `sources.yml`) | One row per booking, as provided |
| Seed | `seeds/hotel_types.csv` | One row per hotel type |
| Staging | `stg_hotel_bookings` | One row per booking |
| Mart | `mart_monthly_bookings_by_hotel` | One row per `hotel` and `arrival_month` |
| Mart | `mart_adr_by_segment_and_hotel` | One row per `market_segment` and `hotel` |

The raw CSV is read with `read_csv_auto(..., nullstr=['NULL', 'NA'], sample_size=-1)` and is never modified. All cleaning happens in staging.

![dbt lineage graph](docs/lineage_graph.png)

## Cleaning and Modeling Decisions

- **Null strings:** The text values `'NULL'` and `'NA'` are converted to true SQL `NULL`s, so aggregations and null checks behave correctly.
- **`agent` as text:** `agent` is an identifier, not a quantity, so it's stored as `VARCHAR` and never summed or averaged.
- **Dates:** `arrival_date` is built from the year, month name, and day columns. `reservation_status_date` is cast to `DATE`.
- **Missing `children`:** Null values are set to `0` in staging.
- **Dropped `company`:** About 94% of rows are missing it, so it's excluded from staging.
- **Free stays:** Bookings with `adr = 0` are flagged with `is_free_stay` in staging and kept. The ADR mart excludes them, so `$0` rows don't pull down paid averages. Volume and cancellation metrics still include them.

## Tests

Data quality tests are defined in `models/schema.yml` and `seeds/schema.yml`. They cover:
- `not_null` and `unique` on key columns
- `accepted_values` on categorical fields such as `hotel` and `market_segment`
- `relationships` from both mart models to the `hotel_types` seed, on `hotel`

![dbt test results](docs/dbt_test_pass.png)

The CI workflow in `.github/workflows/dbt_ci.yml` runs `dbt seed` and `dbt build` on every push, using a small sample fixture so the pipeline can be checked without the full dataset.

## Snowflake Check

The monthly mart is also reproduced in Snowflake (`snowflake/monthly_bookings.sql`). The query cleans null-like strings, builds the arrival date with `TO_DATE`, and computes the same totals and cancellation rate as the DuckDB mart. I loaded the full 119,390-row dataset into `HOTEL_DB.PUBLIC.HOTEL_BOOKINGS` and checked the output against the DuckDB mart on all 52 hotel-month rows.

![Snowflake monthly bookings, first rows](docs/snowflake_monthly_bookings_topp.png)

![Snowflake monthly bookings, last rows](docs/snowflake_monthly_bookings_bottom.png)

The exported result is also available as [`docs/snowflake_monthly_bookings.csv`](docs/snowflake_monthly_bookings.csv).

## Running the Project

1. Download `hotel_bookings.csv` from [Kaggle: Hotel Booking Demand](https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand).
2. Place it at `raw/hotel_bookings.csv` in the project folder.
3. Set up the environment and run the pipeline from the project folder:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install dbt-core dbt-duckdb
dbt seed
dbt run
dbt test
dbt docs generate
dbt docs serve   # opens the docs in your browser
```

## Next Steps
- Port the dbt models to Snowflake with the `dbt-snowflake` adapter, since the monthly query already runs there.
