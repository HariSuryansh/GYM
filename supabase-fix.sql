-- ============================================================
-- GymFlow FIX SCRIPT
-- Run this if you ALREADY set up your database using the
-- original supabase-schema.sql and login/signup isn't working.
--
-- Root cause: the original schema enabled Row Level Security
-- but never added INSERT policies for profiles/members/trainers,
-- and (even with a policy) the client has no active session
-- between signUp() and email verification — so the profile row
-- was never actually created. This script adds the missing
-- policies AND a server-side trigger that creates the profile
-- automatically and reliably.
--
-- Safe to run multiple times.
-- ============================================================

-- Drop old policies so re-running this script doesn't error
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
DROP POLICY IF EXISTS "Users can insert own member record" ON members;
DROP POLICY IF EXISTS "Users can update own member record" ON members;
DROP POLICY IF EXISTS "Users can insert own trainer record" ON trainers;
DROP POLICY IF EXISTS "Owners and trainers insert payments" ON payments;
DROP POLICY IF EXISTS "Trainers and owners insert attendance" ON attendance;
DROP POLICY IF EXISTS "Trainers manage workout plans" ON workout_plans;
DROP POLICY IF EXISTS "Trainers update workout plans" ON workout_plans;
DROP POLICY IF EXISTS "Members view own daily logs" ON daily_logs;
DROP POLICY IF EXISTS "Members insert own daily logs" ON daily_logs;
DROP POLICY IF EXISTS "Members update own daily logs" ON daily_logs;
DROP POLICY IF EXISTS "System can insert notifications" ON notifications;

-- Add the missing INSERT/UPDATE policies
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert own member record" ON members FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own member record" ON members FOR UPDATE USING (
  auth.uid() = user_id OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner')
);

CREATE POLICY "Users can insert own trainer record" ON trainers FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Owners and trainers insert payments" ON payments FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

CREATE POLICY "Trainers and owners insert attendance" ON attendance FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

CREATE POLICY "Trainers manage workout plans" ON workout_plans FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Trainers update workout plans" ON workout_plans FOR UPDATE USING (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

CREATE POLICY "Members insert own daily logs" ON daily_logs FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM members WHERE id = daily_logs.member_id AND user_id = auth.uid())
);
CREATE POLICY "Members update own daily logs" ON daily_logs FOR UPDATE USING (
  EXISTS (SELECT 1 FROM members WHERE id = daily_logs.member_id AND user_id = auth.uid())
);

CREATE POLICY "System can insert notifications" ON notifications FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- ============================================================
-- The real fix: auto-create the profile server-side the moment
-- a user signs up, instead of relying on a client-side insert
-- that has no valid session yet.
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  user_role TEXT;
  user_name TEXT;
  user_phone TEXT;
  end_date DATE;
BEGIN
  user_role := COALESCE(NEW.raw_user_meta_data->>'role', 'member');
  user_name := COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1));
  user_phone := NEW.raw_user_meta_data->>'phone';
  end_date := (CURRENT_DATE + INTERVAL '1 month')::date;

  INSERT INTO public.profiles (id, email, full_name, role, phone)
  VALUES (NEW.id, NEW.email, user_name, user_role, user_phone)
  ON CONFLICT (id) DO NOTHING;

  IF user_role = 'member' THEN
    INSERT INTO public.members (user_id, membership_type, membership_start_date, membership_end_date, status)
    VALUES (NEW.id, 'basic', CURRENT_DATE, end_date, 'active');
  ELSIF user_role = 'trainer' THEN
    INSERT INTO public.trainers (user_id, specialization, experience_years, certification)
    VALUES (NEW.id, '{}', 0, '{}');
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- BACKFILL: create profiles for any account you already signed
-- up with BEFORE running this fix (their profile row is missing)
-- ============================================================
INSERT INTO public.profiles (id, email, full_name, role, phone)
SELECT
  u.id,
  u.email,
  COALESCE(u.raw_user_meta_data->>'full_name', split_part(u.email, '@', 1)),
  COALESCE(u.raw_user_meta_data->>'role', 'member'),
  u.raw_user_meta_data->>'phone'
FROM auth.users u
LEFT JOIN public.profiles p ON p.id = u.id
WHERE p.id IS NULL;

INSERT INTO public.members (user_id, membership_type, membership_start_date, membership_end_date, status)
SELECT p.id, 'basic', CURRENT_DATE, (CURRENT_DATE + INTERVAL '1 month')::date, 'active'
FROM public.profiles p
LEFT JOIN public.members m ON m.user_id = p.id
WHERE p.role = 'member' AND m.id IS NULL;

INSERT INTO public.trainers (user_id, specialization, experience_years, certification)
SELECT p.id, '{}', 0, '{}'
FROM public.profiles p
LEFT JOIN public.trainers t ON t.user_id = p.id
WHERE p.role = 'trainer' AND t.id IS NULL;

-- Done! Existing accounts are backfilled and all future signups
-- will get their profile created automatically.
