-- Eligibility exception detail: records where plan_code mismatches after normalization
WITH nm AS (
  SELECT member_id, coverage_month,
         plan_code AS raw_plan_code,
         UPPER(TRIM(plan_code)) AS norm_plan_code,
         eligible_flag AS raw_eligible_flag
  FROM demo.membership_extract
),
ne AS (
  SELECT member_id, coverage_month,
         plan_code AS enrollment_plan_code,
         UPPER(TRIM(plan_code)) AS enrollment_norm_plan_code,
         eligible_flag AS enrollment_eligible_flag
  FROM demo.enrollment_file
)
SELECT
  ne.coverage_month,
  ne.member_id,
  nm.raw_plan_code,
  ne.enrollment_plan_code,
  nm.norm_plan_code,
  ne.enrollment_norm_plan_code,
  nm.raw_eligible_flag,
  ne.enrollment_eligible_flag
FROM ne
JOIN nm
  ON nm.member_id = ne.member_id
 AND nm.coverage_month = ne.coverage_month
WHERE nm.norm_plan_code <> ne.enrollment_norm_plan_code
ORDER BY ne.coverage_month, ne.member_id
LIMIT 200;