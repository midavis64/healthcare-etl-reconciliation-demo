-- Eligibility validation: compare membership_extract vs enrollment_file
-- Demonstrates normalization to fix messy plan codes and detect mismatches.

WITH normalized_membership AS (
  SELECT
    member_id,
    UPPER(TRIM(plan_code)) AS norm_plan_code,
    coverage_month,
    COALESCE(eligible_flag, false) AS eligible_flag
  FROM demo.membership_extract
),
normalized_enrollment AS (
  SELECT
    member_id,
    UPPER(TRIM(plan_code)) AS norm_plan_code,
    coverage_month,
    eligible_flag
  FROM demo.enrollment_file
)
SELECT
  e.coverage_month,
  COUNT(*) AS records_compared,
  SUM(CASE WHEN m.member_id IS NULL THEN 1 ELSE 0 END) AS missing_in_membership_extract,
  SUM(CASE WHEN m.member_id IS NOT NULL AND m.norm_plan_code <> e.norm_plan_code THEN 1 ELSE 0 END) AS plan_code_mismatches,
  SUM(CASE WHEN m.member_id IS NOT NULL AND m.eligible_flag <> e.eligible_flag THEN 1 ELSE 0 END) AS eligible_flag_mismatches
FROM normalized_enrollment e
LEFT JOIN normalized_membership m
  ON m.member_id = e.member_id
 AND m.coverage_month = e.coverage_month
GROUP BY e.coverage_month
ORDER BY e.coverage_month;