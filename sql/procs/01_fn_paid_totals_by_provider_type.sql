-- Postgres function that mimics a parameterized stored-procedure export pattern.
-- Usage:
--   SELECT * FROM demo.fn_paid_totals_by_provider_type('2024-01-01'::date, '2025-01-01'::date);

CREATE OR REPLACE FUNCTION demo.fn_paid_totals_by_provider_type(p_start_date date, p_end_date date)
RETURNS TABLE (
  calendar_month date,
  provider_type text,
  paid_claim_count bigint,
  total_paid_amount numeric(12,2)
)
LANGUAGE sql
AS $$
  WITH paid_claims AS (
    SELECT
      DATE_TRUNC('month', c.service_date)::date AS calendar_month,
      p.provider_type,
      c.paid_amount
    FROM demo.claims c
    JOIN demo.providers p
      ON p.provider_npi = c.provider_npi
    WHERE c.claim_status = 'PAID'
      AND c.service_date >= p_start_date
      AND c.service_date <  p_end_date
  )
  SELECT
    calendar_month,
    provider_type,
    COUNT(*) AS paid_claim_count,
    SUM(paid_amount)::numeric(12,2) AS total_paid_amount
  FROM paid_claims
  GROUP BY calendar_month, provider_type
  ORDER BY calendar_month, provider_type;
$$;