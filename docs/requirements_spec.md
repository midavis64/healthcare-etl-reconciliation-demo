# Requirements Spec (Demo)

This demo mimics a healthcare payer workflow used for:

1) Provider adjudication reconciliation  
2) Eligibility validation (membership extract vs enrollment file)  
3) Daily/weekly operational reporting

## Data Sources

| Source file | Description | Grain | Key fields |
|---|---|---|---|
| `providers.csv` | Provider reference | Provider | `provider_npi` |
| `members.csv` | Member master | Member | `member_id`, `plan_code` |
| `enrollment_file.csv` | Authoritative enrollment | Member-month | `member_id`, `plan_code`, `coverage_month` |
| `membership_extract.csv` | Upstream membership extract (may be messy) | Member-month | `member_id`, `plan_code`, `coverage_month` |
| `claims.csv` | Claims fact | Claim line (simplified) | `claim_id`, `member_id`, `provider_npi`, `service_date` |
| `payments.csv` | Payments for PAID claims | Claim | `claim_id` |

## Join Keys

- Provider adjudication report:
  - `claims.provider_npi = providers.provider_npi`
  - `calendar_month = DATE_TRUNC('month', service_date)`

- Eligibility validation:
  - `membership_extract.member_id = enrollment_file.member_id`
  - `normalized_plan_code` (trim + uppercase) must match
  - `coverage_month` must match

## Transformations

- Normalize plan codes: `UPPER(TRIM(plan_code))`
- Derive calendar month: `DATE_TRUNC('month', service_date)::date`
- Paid amounts: use `claims.paid_amount` where `claim_status = 'PAID'`

## Refresh Cadence (Demo)

- Raw loads: ad hoc via `scripts/load_raw.py` (or `COPY` commands)
- Reports: run via SQL scripts in `sql/queries/`
- (Optional) Stored procedures for parameterized exports are in `sql/procs/`

## Acceptance Tests (Examples)

- Row counts loaded > 0
- No NULL `provider_npi` in claims
- Eligibility mismatch rate after normalization is below threshold
- Provider adjudication totals match payments totals within tolerance