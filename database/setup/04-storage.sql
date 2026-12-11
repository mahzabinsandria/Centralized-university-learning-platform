-- =====================================================================
-- UniSync database setup — STEP 4 of 5: file storage buckets
-- Run after 03-security.sql. Safe to run more than once.
-- "materials" holds study materials, "assignments" holds assignment and
-- submission files. Both are public so the app's download links work.
-- =====================================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('materials', 'materials', true),
       ('assignments', 'assignments', true)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

-- Logged-in users can upload, replace and delete files in these buckets
DROP POLICY IF EXISTS "UniSync: logged-in users can upload" ON storage.objects;
CREATE POLICY "UniSync: logged-in users can upload" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id IN ('materials', 'assignments'));

DROP POLICY IF EXISTS "UniSync: logged-in users can update" ON storage.objects;
CREATE POLICY "UniSync: logged-in users can update" ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id IN ('materials', 'assignments'));

DROP POLICY IF EXISTS "UniSync: logged-in users can delete" ON storage.objects;
CREATE POLICY "UniSync: logged-in users can delete" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id IN ('materials', 'assignments'));

DROP POLICY IF EXISTS "UniSync: anyone can read files" ON storage.objects;
CREATE POLICY "UniSync: anyone can read files" ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id IN ('materials', 'assignments'));
