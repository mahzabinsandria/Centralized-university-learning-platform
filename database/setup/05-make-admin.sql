-- =====================================================================
-- UniSync database setup — STEP 5 of 5: make your account an admin
-- Run AFTER you have signed up on the website.
-- Replace the email below with the one you signed up with, then Run.
-- =====================================================================

UPDATE public.users
SET role = 'admin', is_verified = TRUE, updated_at = NOW()
WHERE email = 'your-email@example.com';

-- Check: this should show your account with role = admin
SELECT id, email, name, role FROM public.users WHERE role = 'admin';
