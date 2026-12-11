-- =====================================================================
-- UniSync database setup — STEP 3 of 5: access rules (Row Level Security)
-- Run after 02-functions.sql. Safe to run more than once.
--
-- Rule: anyone who is LOGGED IN can use the app's data; visitors who are
-- not logged in can read nothing. The app's pages decide what each role
-- (student / faculty / admin) sees. The one exception: a brand-new
-- sign-up may create its own profile row before it has logged in.
-- =====================================================================

DO $$
DECLARE
  t TEXT;
  app_tables TEXT[] := ARRAY[
    'users', 'courses', 'enrollments', 'teaching_assignments',
    'announcements', 'announcement_recipients', 'deadlines',
    'class_sessions', 'attendance', 'assignments', 'assignment_submissions',
    'study_materials', 'discussions', 'discussion_comments', 'discussion_upvotes',
    'course_evaluations', 'evaluation_submissions', 'complaints',
    'scholarships', 'scholarship_applications',
    'notifications', 'notification_settings', 'activity_logs'
  ];
BEGIN
  FOREACH t IN ARRAY app_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
    EXECUTE format('DROP POLICY IF EXISTS "Logged-in users have full access" ON public.%I', t);
    EXECUTE format(
      'CREATE POLICY "Logged-in users have full access" ON public.%I
         FOR ALL TO authenticated USING (true) WITH CHECK (true)', t);
  END LOOP;
END $$;

-- Sign-up creates the profile right after creating the login, sometimes
-- before the user is logged in (when email confirmation is on).
GRANT INSERT ON public.users TO anon;
DROP POLICY IF EXISTS "New sign-ups can create their profile" ON public.users;
CREATE POLICY "New sign-ups can create their profile" ON public.users
  FOR INSERT TO anon
  WITH CHECK (public.is_auth_user(id));
