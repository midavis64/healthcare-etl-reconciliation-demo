-- Performance demo: explain plan for a representative aggregation.
-- Try with and without a composite index on (claim_status, service_date).
-- (In init we created idx_claims_status_date already.)

EXPLAIN ANALYZE
SELECT
  DATE_TRUNC('month', service_date)::date AS calendar_month,
  COUNT(*) AS paid_claim_count,
  SUM(paid_amount)::numeric(12,2) AS total_paid_amount
FROM demo.claims
WHERE claim_status = 'PAID'
  AND service_date >= DATE '2024-01-01'
  AND service_date <  DATE '2025-01-01'
GROUP BY 1
ORDER BY 1;