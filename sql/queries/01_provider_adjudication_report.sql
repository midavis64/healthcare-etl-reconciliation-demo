-- Provider adjudication report (monthly paid totals by provider type)
-- Output grain: calendar_month, provider_type

WITH paid_claims AS (
  SELECT
    DATE_TRUNC('month', c.service_date)::date AS calendar_month,
    p.provider_type,
    c.paid_amount
  FROM demo.claims c
  JOIN demo.providers p
    ON p.provider_npi = c.provider_npi
  WHERE c.claim_status = 'PAID'
)
SELECT
  calendar_month,
  provider_type,
  COUNT(*) AS paid_claim_count,
  SUM(paid_amount)::numeric(12,2) AS total_paid_amount
FROM paid_claims
GROUP BY calendar_month, provider_type
ORDER BY calendar_month, provider_type;