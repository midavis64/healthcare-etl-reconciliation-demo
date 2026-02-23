# Healthcare ETL Reconciliation Demo

A Dockerized PostgreSQL project that simulates a healthcare payer data
workflow, including eligibility validation, provider adjudication
reporting, reconciliation controls, and parameterized exports.

All data in this repository is synthetic and generated for demonstration
purposes.

------------------------------------------------------------------------

## Overview

This project models a simplified payer analytics environment with the
following core components:

-   Provider reference data
-   Member master data
-   Enrollment file (authoritative eligibility)
-   Membership extract (upstream source with formatting inconsistencies)
-   Claims fact table
-   Payments table

The project focuses on:

-   Eligibility reconciliation and normalization
-   Provider adjudication reporting
-   Control totals and acceptance testing
-   Query performance evaluation
-   Parameterized export patterns

------------------------------------------------------------------------

## Architecture

The environment runs in a Dockerized PostgreSQL instance.

**Tech stack:** - PostgreSQL 16 - Docker / Docker Compose - SQL (CTEs,
joins, aggregation, indexing) - Optional Python helper for quick
aggregation checks

------------------------------------------------------------------------

## Key Workflows

### 1. Eligibility Validation

Compares a membership extract to the authoritative enrollment file.

Validation logic includes:

-   Join on `member_id` and `coverage_month`
-   Normalization of `plan_code` using `TRIM` and `UPPER`
-   Identification of mismatches
-   Monthly reconciliation summary output
-   Exception detail reporting

This models upstream formatting inconsistencies and downstream
validation controls.

------------------------------------------------------------------------

### 2. Provider Adjudication Reporting

Aggregates paid claims by:

-   Calendar month
-   Provider type

Join logic:

-   `claims.provider_npi = providers.provider_npi`
-   `claim_status = 'PAID'`
-   Monthly aggregation via `DATE_TRUNC`

Output includes:

-   Paid claim counts
-   Total paid amounts
-   Month-level summaries

------------------------------------------------------------------------

### 3. Parameterized Export Pattern

Implements a PostgreSQL function that behaves like a stored procedure:

-   Accepts date parameters
-   Returns aggregated adjudication results
-   Enables reusable report execution without hard-coded filters

------------------------------------------------------------------------

### 4. Acceptance Tests & Controls

Basic validation checks include:

-   Row count verification
-   Null integrity checks
-   Control total comparison (claims vs payments)
-   Query-level reconciliation outputs

These simulate lightweight ETL validation safeguards.

------------------------------------------------------------------------

## Setup Instructions

### Start the database

``` bash
docker compose up -d
```

### Load synthetic data

``` bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < scripts/copy_load.sql
```

### Run provider adjudication report

``` bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/01_provider_adjudication_report.sql
```

### Run eligibility validation

``` bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/02_eligibility_validation.sql
```

------------------------------------------------------------------------

## Performance Exploration

To analyze query plans:

``` bash
docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < sql/queries/04_explain_analyze_paid_by_month.sql
```

This can be used to compare sequential scans vs indexed execution paths.

------------------------------------------------------------------------

## Repository Structure

    data/raw/               # Synthetic source files
    sql/init/               # Schema initialization
    sql/queries/            # Reporting and validation queries
    sql/procs/              # Parameterized function
    sql/tests/              # Acceptance checks
    scripts/                # Data load scripts
    docs/                   # Requirements and reconciliation documentation

------------------------------------------------------------------------

## Notes

-   All data is synthetic and randomly generated.
-   This project focuses on SQL-based data validation and reporting
    patterns rather than application-layer development.
-   Designed to model reconciliation and eligibility validation
    workflows commonly found in payer analytics environments.
