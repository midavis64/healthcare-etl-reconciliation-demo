-- Initializes schema and tables for the demo.
-- Runs automatically on first container start because this file is mounted into /docker-entrypoint-initdb.d

CREATE SCHEMA IF NOT EXISTS demo;

CREATE TABLE IF NOT EXISTS demo.providers (
  provider_npi      TEXT PRIMARY KEY,
  provider_name     TEXT NOT NULL,
  provider_type     TEXT NOT NULL,
  state             TEXT NOT NULL,
  active_flag       BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS demo.members (
  member_id   TEXT PRIMARY KEY,
  first_name  TEXT NOT NULL,
  last_name   TEXT NOT NULL,
  dob         DATE NOT NULL,
  plan_code   TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS demo.enrollment_file (
  member_id       TEXT NOT NULL,
  plan_code       TEXT NOT NULL,
  coverage_month  DATE NOT NULL,
  eligible_flag   BOOLEAN NOT NULL,
  PRIMARY KEY (member_id, coverage_month)
);

CREATE TABLE IF NOT EXISTS demo.membership_extract (
  member_id       TEXT NOT NULL,
  plan_code       TEXT,
  coverage_month  DATE NOT NULL,
  eligible_flag   BOOLEAN,
  PRIMARY KEY (member_id, coverage_month)
);

CREATE TABLE IF NOT EXISTS demo.claims (
  claim_id      TEXT PRIMARY KEY,
  member_id     TEXT NOT NULL REFERENCES demo.members(member_id),
  provider_npi  TEXT NOT NULL REFERENCES demo.providers(provider_npi),
  service_date  DATE NOT NULL,
  paid_amount   NUMERIC(12,2) NOT NULL,
  claim_status  TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS demo.payments (
  claim_id           TEXT PRIMARY KEY REFERENCES demo.claims(claim_id),
  paid_amount        NUMERIC(12,2) NOT NULL,
  payment_date       DATE NOT NULL,
  adjustment_amount  NUMERIC(12,2) NOT NULL
);

-- Helpful indexes for report queries
CREATE INDEX IF NOT EXISTS idx_claims_service_date ON demo.claims(service_date);
CREATE INDEX IF NOT EXISTS idx_claims_provider_npi ON demo.claims(provider_npi);
CREATE INDEX IF NOT EXISTS idx_claims_status_date ON demo.claims(claim_status, service_date);

-- NOTE: Data load is done via scripts/copy_load.sql after container is up.