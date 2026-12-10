cat << 'EOF' > README.md
# Hotel Bookings dbt + DuckDB Project

A lightweight analytics engineering project transforming the Kaggle Hotel Booking Demand dataset using **dbt Core** (`dbt-duckdb`) and **DuckDB**.

## Architecture & Grain
- **Source (`models/sources.yml`):** Reads raw records from `raw/hotel_bookings.csv` (from the Kaggle *Hotel Booking Demand* dataset) via `read_csv_auto(..., nullstr=['NULL', 'NA'], sample_size=-1)` without modifying the raw file.
- **Seed (`seeds/hotel_types.csv`):** Reference lookup table mapping `hotel` (`City Hotel`, `Resort Hotel`) to `hotel_category` and `typical_setting`. Grain: **one row per hotel type**.
- **Staging (`models/staging/stg_hotel_bookings.sql`):** Cleans and standardizes booking records while preserving raw source data. Grain: **one row per hotel booking record**.
- **Marts (`models/marts/`):**
  - `mart_monthly_bookings_by_hotel.sql`: Monthly booking volume, cancellations, and cancellation rate. Grain: **one row per `hotel` and `arrival_month`**.
  - `mart_adr_by_segment_and_hotel.sql`: Paid booking counts and ADR metrics (`avg_adr`, `min_adr`, `max_adr`) excluding free stays. Grain: **one row per `market_segment` and `hotel`**.

### Lineage Graph
![dbt Lineage Graph](docs/lineage_graph.png)

## Key Cleaning & Modeling Decisions
- **String `'NULL'` and `'NA'` values:** Converted to true SQL `NULL`s so aggregations and null checks behave accurately.
- **`agent` data type:** Kept as `VARCHAR` (text identifier) rather than a numeric measure.
- **Dates (`arrival_date`, `reservation_status_date`):** Parsed arrival year, month name, and day into a `DATE` (`arrival_date`) and cast `reservation_status_date` to `DATE`.
- **Missing `children`:** Defaulted missing/null values to `0` (`INTEGER`) in staging.
- **Dropped `company`:** Excluded from `stg_hotel_bookings` due to ~94% missingness.
- **Free stays (`is_free_stay`):** Flagged `adr = 0` in staging (`is_free_stay`) and filtered `not is_free_stay` inside `mart_adr_by_segment_and_hotel` rather than deleting rows in staging, keeping free stays available for occupancy/volume analysis while preventing `$0` rows from skewing paid ADR.

## Tests
Data quality tests are defined in `models/schema.yml` and `seeds/schema.yml`, covering `not_null`, `unique`, `accepted_values`, and `relationships` across staging, seeds, and marts.

![dbt Test Results](docs/dbt_test_pass.png)

## How to Run
1. Download `hotel_bookings.csv` from Kaggle (*Hotel Booking Demand*) and place it at `raw/hotel_bookings.csv`.
2. Set up the environment and run the pipeline:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install dbt-core dbt-duckdb
cd hotel_bookings_dbt
dbt seed
dbt run
dbt test
dbt docs generate