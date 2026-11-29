# FRED Energy Research Database — Implementation Status

**Updated:** November 29, 2026 — Milestone 6 (final submission preparation)  
**Project deadline:** November 30, 2026  
**Video demonstration:** December 7, 2026

## 1. Current status

| Milestone | Scope | Status |
|---|---|---|
| 1–2 | PostgreSQL connection, initial ingestion, normalized schema and isolated tests | Completed; previously tested |
| 3 | Live research-model migration, expanded FRED mapping and monthly view | Completed in development; previously verified |
| 4 | Optional R integration using DBI/RPostgres | Completed in development; bonus research work, not the core CS457 deliverable |
| 5 | Python/Streamlit interface and database-backed queries | Implemented; previously demonstrated locally |
| 6 | Regression tests, reproducible setup, documentation and submission packaging | In progress |

This status distinguishes the implementation visible in GitHub from previously reported local development results. The November 29 repository review is a source-code review, not a fresh execution against the local PostgreSQL database. Final runtime checks remain open.

## 2. Repository layout

```text
projects/
├── app/
│   ├── db.py
│   └── streamlit_app.py
├── config/series_mapping.json
├── docs/
│   ├── DesignDoc.md
│   ├── ImplementationStatus.md
│   └── UML.md
├── sql/
│   ├── schema.sql
│   ├── migrations/001_add_research_model.sql
│   ├── views/electricity_research_monthly.sql
│   └── queries_4_demo.sql
├── src/
│   ├── config.py
│   ├── database.py
│   ├── fred_api.py
│   ├── init_db.py
│   ├── ingest.py
│   ├── mapping.py
│   └── validate_db.py
├── tests/
│   ├── test_database.py
│   ├── test_ingest.py
│   └── test_mapping.py
└── requirements.txt
```

Local-only development files include `.env`, `.venv/`, the earlier `FredPOC/` exploration and backups. They are excluded by Git ignore rules. The repository currently tracks `streamlit.log`; review it and remove generated output from the submission if unnecessary.

Development environment previously verified: Ubuntu/WSL, Python 3.12, PostgreSQL 16.15, Psycopg 3.3.6, Streamlit 1.65.0, pandas, requests and python-dotenv. Plotly is used by the UI.

## 3. Implemented database and ingestion

Five base relations: `category`, `metric`, `source`, `series` and `observations`. Four foreign keys link them; observations have composite primary key `(series_id, date)`. The schema uses DOUBLE PRECISION for observation values, permits missing values as SQL NULL, and retains nullable metric/source links for migration compatibility. See [DesignDoc.md](DesignDoc.md) and [UML.md](UML.md) for the design and relationships.

- `src/config.py` loads the project environment; `src/database.py` opens Psycopg connections.
- `src/fred_api.py` retrieves and cleans FRED metadata and observations.
- `src/mapping.py` validates local research classifications before external I/O.
- `src/ingest.py` retrieves and prepares FRED data before opening the database transaction, then upserts the five related tables. Each series is atomic; repeated ingestion updates existing records without duplicate keys.
- `src/init_db.py` installs the complete base-table schema in a new database. The one-time migration is for existing two-table databases, not new installations.
- `src/validate_db.py` checks structure, keys, orphans, duplicates and the original migration-preservation fixture in read-only mode.

### Configured research series

All seven are sourced from FRED. The first six observation counts below are previously reported November development results, not counts retrieved from GitHub.

| FRED ID | Category | Metric | Previously observed rows |
|---|---|---|---:|
| APU000072610 | Price | Electricity Price | 575 |
| CAPG2211S | Capacity | Utility Capacity | 717 |
| CAPUTLG2211S | Utilization | Capacity Utilization | 717 |
| TLPWRCONS | Investment | Total Power Construction | 297 |
| PRPWRCONS | Investment | Private Power Construction | 405 |
| PBPWRCONS | Investment | Public Power Construction | 297 |
| IPG22112S | Infrastructure Activity | Transmission/Distribution Activity | Verify final count |

The previously reported price series contained two SQL NULL observations. FRED can revise or extend these series; rerun the coverage queries for final submission counts.

## 4. Database-generated information and UI

```text
FRED API → Python ingestion / mapping → PostgreSQL base tables
                                               ↓
                                 electricity_research_monthly
                                               ↓
                                   app/db.py (Psycopg)
                                               ↓
                                   Streamlit / Plotly UI
```

The monthly view aligns seven numeric series by observation date using LEFT JOINs from the electricity-price series, restricted to dates from January 2002. The previously reported R query returned 297 monthly rows (January 2002–September 2026), with one missing electricity-price value and no missing values in the other six view columns. Refresh and verify coverage before submission.

`app/db.py` loads the same local environment configuration, maintains an allowlist of seven selectable metric columns and their display units, and retrieves date/value pairs with a parameterized date range and a safely quoted SQL identifier. `app/streamlit_app.py` supplies metric and date-range selectors, a Plotly time-series chart with units, a query-results table and a returned-row count. It handles invalid/incomplete selections, missing data and database-query errors. The UI queries persisted PostgreSQL data rather than calling FRED directly.

The optional R integration uses the same view for statistical research. It is separate from the Python UI and not required to run the CS457 application.

## 5. Setup and execution (development procedure)

Run from the `projects/` directory. A PostgreSQL role and database must already exist (development names: `fred_user`, `fred_db`), and the role needs appropriate privileges. Create a local `.env` with `FRED_API_KEY`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST` and `DB_PORT`. Never commit real credentials.

```bash
python3 -m venv .venv
source .venv/bin/activate
# requirements.txt is currently empty; provisional runtime dependencies:
python -m pip install requests pandas python-dotenv "psycopg[binary]" streamlit plotly
python -m pip check

# New database only:
python -m src.init_db
python -m src.ingest --all

# Install the view separately using the same database and role:
psql -h localhost -U fred_user -d fred_db -X -v ON_ERROR_STOP=1 \
  -f sql/views/electricity_research_monthly.sql

# Inspect persisted data (read-only SQL):
psql -h localhost -U fred_user -d fred_db -X -v ON_ERROR_STOP=1 \
  -f sql/queries_4_demo.sql

python -m streamlit run app/streamlit_app.py
```

Adjust host, port and role to match the local configuration. Live ingestion requires a valid FRED API key; viewing an already populated database does not. The view must be installed separately because `src.init_db` creates only the base tables. This procedure needs a fresh-environment verification before being treated as final grader instructions.

## 6. Testing and historical results

The repository contains 24 test methods (1 connection, 15 ingestion/integration, 8 mapping). The October automated run reported 24 passing tests in 1.263 seconds. The historical disposable `fred_slice_test` database successfully loaded 716 CAPG2211S observations through August 2026, and reingestion preserved counts. These are historical results, not a new November test run.

```bash
python -m unittest discover -s tests
```

The suite covers mapping validation, mocked FRED HTTP responses, pre-transaction retrieval, migration preservation, clean schema, upserts, rollback, duplicate prevention, SQL NULL storage and validator behavior. The configured connection test requires local PostgreSQL; disposable-cluster tests need PostgreSQL server binaries and may skip if unavailable. There are no dedicated Streamlit tests in the repository.

**Regression identified by source inspection:** `tests/test_mapping.py::test_default_mapping` asserts that the configured IDs are exactly `APU000072610` and `CAPG2211S`. The current mapping contains seven IDs, so this assertion is expected to fail until the test is updated to reflect the expanded configuration. The historical 24-test pass must not be interpreted as a current pass.

**Important:** `src.validate_db.py` still checks for exactly 574 electricity-price observations and two NULLs, the original migration preservation baseline. This is valid for its historical fixture, but the live series was subsequently reported at 575 rows. Do not treat a count mismatch after a legitimate refresh as evidence of corruption. Review the validator for final live-data validation; use the read-only demo queries to inspect actual counts and coverage.

## 7. Milestone 6 — remaining submission work

- [x] Review repository implementation and update the project documentation.
- [x] Confirm schema, mapping, monthly view, Python query layer and UI are present in GitHub.
- [ ] Confirm professor's required submission format and database distribution method.
- [ ] Populate and verify `requirements.txt` (currently empty).
- [ ] Review/update the fixed-count migration validator for current live data; preserve the historical test fixture.
- [ ] Update the two-series default-mapping test to reflect all seven configured IDs.
- [ ] Run the complete test suite and record current results and any skips.
- [ ] Run `sql/queries_4_demo.sql` against the final database; record counts, missing values and integrity results for all seven series.
- [ ] Smoke-test all metric selections, units, date filtering and query-results table.
- [ ] Verify a clean installation, including separate view creation and data loading or restoration.
- [ ] Resolve grader access to a FRED API key or provide a suitable sanitized database snapshot if permitted.
- [ ] Review stale source README instructions and generated logs; ensure no secrets or unnecessary files are packaged.
- [ ] Finalize grader-facing setup instructions, commit/push and submit November 30.

The December 7 video demonstration is a separate task after submission. The read-only demo script provides queries for table/constraint inspection, record counts, research classifications, view coverage and integrity checks.
