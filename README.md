# healthcare-etl-reconciliation-demo

A portfolio-ready demo that mirrors a **healthcare payer** workflow:

- Provider adjudication reconciliation report (monthly paid totals by provider type)
- Eligibility validation (membership extract vs enrollment file)
- ETL-style exception surfacing and basic acceptance tests
- Parameterized export pattern (Postgres function as a stand-in for stored procedures)

> Everything is **synthetic** data generated for interview/portfolio purposes.

## Stack

- PostgreSQL (Docker)
- SQL (CTEs, joins, aggregates, basic indexing)
- Optional Python helper for quick local stats

## Quick Start

### 1) Start Postgres

```bash
docker compose up -d
```

This initializes tables via `sql/init/001_init.sql`.

### 2) Load demo CSVs into Postgres

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < scripts/copy_load.sql
```

### 3) Run the key reports

**Provider adjudication report (monthly totals)**

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/01_provider_adjudication_report.sql
```

**Eligibility validation summary**

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/02_eligibility_validation.sql
```

**Eligibility exception details (sample)**

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/03_eligibility_exceptions.sql
```

### 4) Run acceptance tests

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/tests/01_acceptance_tests.sql
```

## Parameterized export pattern

Create the function:

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/procs/01_fn_paid_totals_by_provider_type.sql
```

Run it:

```bash
docker exec -it healthcare_demo_pg psql -U analyst -d healthcare_demo
```

Then inside psql:

```sql
SELECT * FROM demo.fn_paid_totals_by_provider_type('2024-01-01'::date, '2025-01-01'::date);
```

## Performance demo

Run:

```bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/04_explain_analyze_paid_by_month.sql
```

Look for whether the plan uses indexes (vs sequential scans) and compare runtimes if you drop/recreate indexes.

## Repo structure

- `data/raw/` – synthetic CSVs
- `sql/init/` – schema + table creation
- `scripts/copy_load.sql` – `\copy` loads from mounted CSVs
- `sql/queries/` – the actual reports + validations
- `sql/tests/` – acceptance tests
- `docs/` – requirements spec + reconciliation log template

## Interview talking points this repo supports

- “Provider adjudication report”: joining provider reference + claims, grouping paid amounts by month/type
- “Eligibility validation”: normalization (trim/upper), mismatch detection, exception reporting
- “ETL validation mindset”: acceptance tests, control totals, reconciliation log template
- “Troubleshooting”: investigate mismatches, isolate exceptions, verify fixes with aggregates