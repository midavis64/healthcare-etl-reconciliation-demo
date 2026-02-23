-- Run this after the container is up:
-- docker exec -i healthcare_demo_pg psql -U analyst -d healthcare_demo < scripts/copy_load.sql

\copy demo.providers FROM '/data/raw/providers.csv' WITH (FORMAT csv, HEADER true);
\copy demo.members FROM '/data/raw/members.csv' WITH (FORMAT csv, HEADER true);
\copy demo.enrollment_file FROM '/data/raw/enrollment_file.csv' WITH (FORMAT csv, HEADER true);
\copy demo.membership_extract FROM '/data/raw/membership_extract.csv' WITH (FORMAT csv, HEADER true);

\copy demo.claims FROM '/data/raw/claims.csv' WITH (FORMAT csv, HEADER true);
\copy demo.payments FROM '/data/raw/payments.csv' WITH (FORMAT csv, HEADER true);