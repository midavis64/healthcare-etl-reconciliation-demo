-- Basic acceptance checks (run after loading data)

-- 1) Ensure tables have data
SELECT 'providers' AS table, COUNT(*) AS row_count FROM demo.providers
UNION ALL
SELECT 'members', COUNT(*) FROM demo.members
UNION ALL
SELECT 'enrollment_file', COUNT(*) FROM demo.enrollment_file
UNION ALL
SELECT 'membership_extract', COUNT(*) FROM demo.membership_extract
UNION ALL
SELECT 'claims', COUNT(*) FROM demo.claims
UNION ALL
SELECT 'payments', COUNT(*) FROM demo.payments;

-- 2) NULL checks
SELECT COUNT(*) AS null_provider_npi FROM demo.claims WHERE provider_npi IS NULL;
SELECT COUNT(*) AS null_member_id FROM demo.claims WHERE member_id IS NULL;

-- 3) Control total: paid claims vs payments (should be close; payments includes adjustment_amount separately)
SELECT
  (SELECT SUM(paid_amount) FROM demo.claims WHERE claim_status='PAID')::numeric(12,2) AS sum_paid_in_claims,
  (SELECT SUM(paid_amount) FROM demo.payments)::numeric(12,2) AS sum_paid_in_payments;