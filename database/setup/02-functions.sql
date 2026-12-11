-- =====================================================================
-- UniSync database setup — STEP 2 of 5: functions the app calls
-- Run after 01-tables.sql. Safe to run more than once.
-- =====================================================================

-- Supabase keeps pgcrypto (for hashing) in the "extensions" schema
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- Current semester, e.g. 'Fall 2026'
CREATE OR REPLACE FUNCTION public.get_current_semester()
RETURNS VARCHAR
LANGUAGE sql STABLE
AS $$
  SELECT (CASE
    WHEN EXTRACT(MONTH FROM CURRENT_DATE) BETWEEN 1 AND 4 THEN 'Spring '
    WHEN EXTRACT(MONTH FROM CURRENT_DATE) BETWEEN 5 AND 8 THEN 'Summer '
    ELSE 'Fall '
  END || EXTRACT(YEAR FROM CURRENT_DATE)::INT)::VARCHAR
$$;

-- Anonymous fingerprint of (student, course, semester) for evaluations
CREATE OR REPLACE FUNCTION public.generate_evaluation_hash(student_id UUID, course_id UUID, semester VARCHAR)
RETURNS VARCHAR
LANGUAGE sql IMMUTABLE
SET search_path = public, extensions
AS $$
  SELECT encode(extensions.digest($1::text || $2::text || $3, 'sha256'), 'hex')::VARCHAR
$$;

-- Has this student already evaluated this course this semester? (either evaluation page)
CREATE OR REPLACE FUNCTION public.has_submitted_evaluation(student_id UUID, course_id UUID, semester VARCHAR)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, extensions
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.course_evaluations ce
    WHERE ce.course_id = $2
      AND ce.submission_hash = public.generate_evaluation_hash($1, $2, $3)
  ) OR EXISTS (
    SELECT 1 FROM public.evaluation_submissions es
    WHERE es.user_id = $1 AND es.course_id = $2 AND es.semester = $3
  )
$$;

-- Number of applications per status for one scholarship
CREATE OR REPLACE FUNCTION public.get_application_counts_by_status(scholarship_id_param UUID)
RETURNS TABLE (status VARCHAR, count BIGINT)
LANGUAGE sql STABLE
AS $$
  SELECT sa.status, COUNT(*)::BIGINT
  FROM public.scholarship_applications sa
  WHERE sa.scholarship_id = scholarship_id_param
  GROUP BY sa.status
$$;

-- Used by the security rules in step 3: is this id a real sign-up?
CREATE OR REPLACE FUNCTION public.is_auth_user(uid UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM auth.users WHERE id = uid)
$$;

GRANT EXECUTE ON FUNCTION public.is_auth_user(UUID) TO anon, authenticated;
