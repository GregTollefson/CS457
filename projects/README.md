# CS457 — FRED Energy Research Database

**Developer:** Greg Tollefson 
**GitHub:** https://github.com/GregTollefson/CS457
**Final project submission:** November 30, 2026  
**Database:** PostgreSQL 16  
**Application:** Python 3.12 / Streamlit  
**External Data source:** Federal Reserve Economic Data (FRED)

## 1. Project overview

This project provides a relational database and an interactive interface for exploring U.S. electricity prices, utility capacity, capacity utilization, and electric-power infrastructure investment. It demonstrates data acquisition, relational modeling, normalization, persistent storage, SQL queries, and a database-backed Python user interface.

> **Note to the grader:** This submission includes a populated PostgreSQL database snapshot, `data/fred_db.dump`, exported on November 29, 2026. **No FRED API key is required to install, run, test, or evaluate the submitted application.** The ingestion code is included to demonstrate how the database was populated and how it can be refreshed or extended in the future. Running ingestion is not necessary for grading.

## 2. Software prerequisites

The project was developed on Ubuntu under Windows Subsystem for Linux (WSL). The commands below assume Ubuntu/Linux or WSL and a regular (non-root) user account with access to a local PostgreSQL server.

- Python 3.12 (development version: 3.12.3), including `venv` and `pip`
- PostgreSQL 16 server and command-line tools (`psql`, `pg_restore`, `createuser`, `createdb`); the snapshot was exported using PostgreSQL 16.15
- A web browser
- Internet access for installing Python dependencies, if not already installed; no FRED or GitHub access is needed for normal evaluation after setup

If the prerequisites are not installed, on Ubuntu 24.04:

```bash
sudo apt update
sudo apt install python3 python3-venv postgresql postgresql-client
```

## 3. Installation and setup

Extract the submission ZIP and open a terminal in the extracted project directory (the directory containing this README).

### Step 1 — Set up Python

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m pip check
```

The requirements file contains the project's pinned primary Python dependencies, including Psycopg, pandas, Streamlit, and Plotly. The expected dependency check is `No broken requirements found.`

### Step 2 — Create a PostgreSQL role and empty database

Start PostgreSQL if it is not already running:

```bash
sudo service postgresql start
```

Create a dedicated PostgreSQL user (role) for the application:

```bash
sudo -u postgres createuser --pwprompt fred_user
```

When prompted:

1. Enter a new local password of your choosing for `fred_user`.
2. Enter the same password again to confirm it.
3. **Remember this password**. You will use it in the `.env` configuration file in Step 3 and when restoring the database in Step 4.

This is a one-off password for the new PostgreSQL role for the purpose of testing this project, not the project author's password or your Linux administrator password. The application role does not require PostgreSQL superuser privileges.

Next, create an empty database owned by `fred_user`:

```bash
sudo -u postgres createdb --owner=fred_user fred_db
```

If `fred_user` already exists, skip the user creation command and reuse the role with its known password. If `fred_db` already exists, choose a new, unused database name instead of `fred_db`. Use that name in the `createdb` command, the `.env` file, the restore command, and any subsequent SQL commands.

**Do not restore over an existing populated database.**

### Step 3 — Configure the application connection

From the extracted project directory, copy the supplied configuration template to a new local configuration file:

```bash
cp .env.example .env
nano .env
```

The configuration template contains:

```ini
DB_NAME=fred_db
DB_USER=fred_user
DB_PASSWORD=your_password_here
DB_HOST=localhost
DB_PORT=5432
FRED_API_KEY=
```

Edit the `.env` file as follows:

1. Replace `your_password_here` on the `DB_PASSWORD` line with the actual PostgreSQL password you selected for `fred_user` in Step 2. Do not change the variable name `DB_PASSWORD`.
2. Leave `FRED_API_KEY=` blank. A FRED API key is not required for grading because the submission includes a populated database.
3. Leave all other settings unchanged if you followed the default database setup. If you selected a different database name, username, host, or port, enter the corresponding values.
4. If using Nano, save the file by pressing `Ctrl+O`, then `Enter`, and exit by pressing `Ctrl+X`.

Keep `.env` local and do not share or commit it. The supplied `.env.example` template contains placeholders only and does not need to be edited.

### Step 4 — Restore the submitted database

From the extracted project directory, run:

```bash
pg_restore -h localhost -p 5432 -U fred_user -d fred_db \
    --no-owner --no-privileges --exit-on-error --single-transaction \
    data/fred_db.dump
```

When prompted for a password, enter the same PostgreSQL password assigned to `fred_user` in Step 2 and entered in `.env` in Step 3. If you chose a different database name or connection setting, substitute it in the command above. PostgreSQL command-line tools do not automatically read the application's `.env` file.

A successful restore creates all five base tables, their data, primary and foreign keys, uniqueness constraints, identity sequences, and the `electricity_research_monthly` view.

**Do not run `src.init_db`, the migration script, or the FRED ingestion pipeline before or after restoring the archive for normal grading.** The dump already contains the complete database schema, populated data, and view. No FRED API key is needed.

### Step 5 — Launch the application

With the virtual environment activated, run:

```bash
python -m streamlit run app/streamlit_app.py
```

Open the local URL printed by Streamlit (normally `http://localhost:8501`). To stop the application, press `Ctrl+C` in the terminal.

## 4. Using the Streamlit interface

1. Select a research metric from the drop-down menu.
2. Choose a start and end date (the research view begins in January 2002).
3. Inspect the time-series chart, including its measurement units.
4. Review the query-results table and the database row count below the chart.

Seven research metrics are available:

| Metric | FRED series ID |
|---|---|
| Electricity Price | `APU000072610` |
| Utility Capacity | `CAPG2211S` |
| Capacity Utilization | `CAPUTLG2211S` |
| Total Power Construction | `TLPWRCONS` |
| Private Power Construction | `PRPWRCONS` |
| Public Power Construction | `PBPWRCONS` |
| Transmission / Distribution | `IPG22112S` |

For a quick demonstration, select Electricity Price and a date range from January 2020 through September 2026, then switch to another metric. Both the chart and tabular results are generated from PostgreSQL queries. The UI does not contact FRED.

## 5. Database inspection and testing

### Validate the restored database

```bash
python -m src.validate_db
```

The read-only validator checks required tables, primary and foreign keys, uniqueness constraints, orphan references, duplicate identifiers, and the electricity-price observation count. Live validation requires at least 500 price observations rather than a fixed historical count. Missing price values are reported for information. The development database contained 575 price observations, including two SQL NULL values, before the final snapshot was exported.

A successful validation exits with status 0. Historical migration-preservation checks are exercised separately by the automated tests.

### Inspect the database using SQL

```bash
psql -h localhost -p 5432 -U fred_user -d fred_db \
    -X -v ON_ERROR_STOP=1 -f sql/queries_4_demo.sql
```

If you selected a different database name or role, substitute it in this command.

The read-only demonstration queries show table definitions, key constraints, row counts, research classifications, date coverage, missing values, the research view, and referential-integrity checks. They do not create or change database records.

### Run the automated tests

```bash
python -m unittest discover -s tests -v
```

The development regression suite passed all 24 tests. The suite checks database connectivity, mapping validation, FRED response handling, schema initialization, migration preservation, transactional ingestion, idempotence, and SQL NULL handling.

FRED HTTP requests are mocked; an API key is not needed. The connection test uses the database configured in `.env` and performs a SELECT only. The database-write integration tests use an isolated temporary PostgreSQL cluster. Run the tests as a non-root user on Linux/WSL with PostgreSQL server binaries available; the isolated-cluster tests may be skipped if those binaries are missing.

## 6. Database design and application architecture

The database uses five normalized base relations:

| Relation | Responsibility |
|---|---|
| `category` | Broad research classifications |
| `metric` | Specific research measurements within a category |
| `source` | External data provider |
| `series` | Time-series identifiers, metadata, and classification references |
| `observations` | Dated numerical measurements for each series |

The database is designed in Third Normal Form (3NF) under the stated functional dependencies. The composite primary key `(series_id, date)` prevents duplicate observations. Foreign keys maintain referential integrity, while SQL NULL represents missing observations.

The derived view `electricity_research_monthly` uses LEFT JOINs to align the seven series by the electricity-price observation dates from January 2002 onward. It is a queryable view, not a sixth stored base table.

### Original data acquisition workflow

```text
FRED API
   ↓
Python retrieval, cleaning, mapping and ingestion
   ↓
PostgreSQL normalized base tables
   ↓
Database snapshot (included in submission)
```

### Grader evaluation workflow

```text
Submitted PostgreSQL snapshot
   ↓
Restored PostgreSQL database and monthly research view
   ↓
Python / Psycopg query layer
   ↓
Streamlit charts and query-results table
```

The UI uses an allowlist of supported metric columns and parameterized date filters. Data is stored persistently in PostgreSQL, and user-facing information is generated by database queries through the Python application layer.

## 7. Repository and submission organization

```text
project/
├── README.md
├── .env.example
├── requirements.txt
├── app/
│   ├── db.py
│   └── streamlit_app.py
├── config/
│   └── series_mapping.json
├── data/
│   └── fred_db.dump
├── docs/
│   ├── DesignDoc.md
│   └── UML.md
│   └── electricity_analysis.pdf
├── sql/
│   ├── schema.sql
│   ├── queries_4_demo.sql
│   ├── migrations/
│   └── views/
├── src/
│   ├── config.py
│   ├── database.py
│   ├── fred_api.py
│   ├── init_db.py
│   ├── ingest.py
│   ├── mapping.py
│   └── validate_db.py
└── tests/
```

Further documentation:

- [Design document](docs/DesignDoc.md): system architecture, relational schema, ERD, functional dependencies and 3NF justification.
- [UML diagram](docs/UML.md): complete five-table relational diagram and cardinalities.
- [Source repository](https://github.com/GregTollefson/CS457): development history; repository access is not required to grade the ZIP submission.

## 8. Optional: Refresh data from FRED

**Skip this section for normal grading.** The restored database is ready to use without external data access.

To retrieve current observations in the future, obtain a FRED API key and set `FRED_API_KEY` in the local `.env` file. With the application database already initialized or restored, run:

```bash
python -m src.ingest --all
```

Alternatively, refresh a single configured series:

```bash
python -m src.ingest --series APU000072610
```

Ingestion retrieves metadata and observations, validates the research mapping, and upserts records within a transaction per series. Existing observations are updated rather than duplicated. FRED may publish additional observations or revise existing values; the live dataset may therefore differ from the submitted snapshot.

The `config/series_mapping.json` file defines the research classifications. New compatible numerical time series can be added without changing the five base tables; making an additional metric available in the current UI also requires updating the research view and the application metric configuration.

The SQL schema and migration files are included for design inspection and future maintenance. For a brand-new database built from FRED instead of the snapshot, initialize the base schema with `python -m src.init_db`, ingest the configured series, and install `sql/views/electricity_research_monthly.sql` using `psql`. The historical migration is intended only for upgrading the original two-table prototype.

## 9. Troubleshooting

| Problem | Suggested check |
|---|---|
| PostgreSQL connection refused | Verify the service is running and the configured host and port are correct. |
| Password authentication failed | Confirm the password in `.env` matches the PostgreSQL role password. |
| Relation or view does not exist | Verify the restore completed successfully and the application points to the restored database. |
| Port 8501 already in use | Launch with `python -m streamlit run app/streamlit_app.py --server.port 8502`. |
| No data shown | Choose a date range covered by the submitted snapshot and check the database query results. |
| FRED API key missing | No key is needed for the submitted application; only optional live ingestion requires one. |

If connection settings are also defined in the shell environment, they can take precedence over values in `.env`. Check for conflicting settings without printing credentials.

## 10. Data source

Data was retrieved from [Federal Reserve Economic Data (FRED)](https://fred.stlouisfed.org/), provided by the Federal Reserve Bank of St. Louis. The database retains original FRED series identifiers and metadata for reference. The submitted snapshot represents the data available in the development database at the time of export.

## 11. Future Work 

### Statistical Analysis

The database provides a foundation for more advanced statistical research using R. An example of this work is included in `docs/electricity_analysis.pdf`, which demonstrates the use of PostgreSQL data for investigating relationships between electricity prices, utility capacity, capacity utilization, and infrastructure investment.

This analysis illustrates potential future applications of the database and is supplementary to the core CS457 project. R is not required to install, run, or evaluate the submitted application.

### Integration of Additional Data Sources 

The relational database was designed to support expansion beyond Federal Reserve Economic Data (FRED). One potential extension is the integration of data from the U.S. Energy Information Administration (EIA), which provides information on electricity generation, consumption, fuel costs, generating capacity, and regional energy markets.

The existing category, metric, and source relations provide a flexible framework for incorporating additional economic and energy-related datasets. Supporting EIA would involve extending the Python API adapter, extending the series mapping configuration, and integrating the retrieved data into the existing ingestion pipeline. Additional SQL views and Streamlit visualizations would then be developed to support new research objectives.

The normalized database design minimizes the need for structural changes when incorporating additional numeric time-series data.  Ultimately, the application could evolve into a broader energy research platform that combines information from multiple data providers within a common relational database, supporting both interactive exploration and advanced statistical analysis.