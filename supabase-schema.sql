-- GymFlow Database Schema
-- Run this in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT CHECK (role IN ('owner', 'trainer', 'member')) NOT NULL,
  phone TEXT,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Members table
CREATE TABLE IF NOT EXISTS members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  membership_type TEXT CHECK (membership_type IN ('basic', 'premium', 'elite')) DEFAULT 'basic',
  membership_start_date DATE NOT NULL,
  membership_end_date DATE NOT NULL,
  status TEXT CHECK (status IN ('active', 'expired', 'suspended')) DEFAULT 'active',
  emergency_contact TEXT,
  emergency_phone TEXT,
  medical_conditions TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trainers table
CREATE TABLE IF NOT EXISTS trainers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  specialization TEXT[],
  experience_years INTEGER,
  certification TEXT[],
  bio TEXT,
  hourly_rate DECIMAL(10, 2),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trainer-Member assignments
CREATE TABLE IF NOT EXISTS trainer_assignments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  trainer_id UUID REFERENCES trainers(id) ON DELETE CASCADE,
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  assigned_date DATE DEFAULT CURRENT_DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Payments table
CREATE TABLE IF NOT EXISTS payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  amount DECIMAL(10, 2) NOT NULL,
  payment_type TEXT CHECK (payment_type IN ('membership', 'renewal', 'upgrade', 'training')) NOT NULL,
  payment_method TEXT CHECK (payment_method IN ('cash', 'card', 'upi', 'online')) NOT NULL,
  status TEXT CHECK (status IN ('pending', 'completed', 'failed', 'refunded')) DEFAULT 'pending',
  transaction_id TEXT,
  payment_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Attendance table
CREATE TABLE IF NOT EXISTS attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  check_in_time TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  check_out_time TIMESTAMP WITH TIME ZONE,
  date DATE DEFAULT CURRENT_DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Workout Plans table
CREATE TABLE IF NOT EXISTS workout_plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  trainer_id UUID REFERENCES trainers(id) ON DELETE SET NULL,
  plan_name TEXT NOT NULL,
  description TEXT,
  start_date DATE NOT NULL,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Exercises table
CREATE TABLE IF NOT EXISTS exercises (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  category TEXT CHECK (category IN ('strength', 'cardio', 'flexibility', 'balance')) NOT NULL,
  equipment_needed TEXT[],
  difficulty_level TEXT CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')) NOT NULL,
  calories_per_hour DECIMAL(10, 2),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Workout exercises (linking table)
CREATE TABLE IF NOT EXISTS workout_exercises (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  workout_plan_id UUID REFERENCES workout_plans(id) ON DELETE CASCADE,
  exercise_id UUID REFERENCES exercises(id) ON DELETE CASCADE,
  sets INTEGER,
  reps INTEGER,
  duration_minutes INTEGER,
  rest_seconds INTEGER,
  day_of_week TEXT CHECK (day_of_week IN ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Daily logs table
CREATE TABLE IF NOT EXISTS daily_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  log_date DATE DEFAULT CURRENT_DATE,
  calories_consumed INTEGER,
  calories_burned INTEGER,
  water_intake_ml INTEGER,
  weight_kg DECIMAL(5, 2),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Completed exercises table
CREATE TABLE IF NOT EXISTS completed_exercises (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  exercise_id UUID REFERENCES exercises(id) ON DELETE CASCADE,
  workout_plan_id UUID REFERENCES workout_plans(id) ON DELETE SET NULL,
  sets_completed INTEGER,
  reps_completed INTEGER,
  duration_minutes INTEGER,
  calories_burned DECIMAL(10, 2),
  completed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  notes TEXT
);

-- Messages/Chat table
CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sender_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  receiver_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- CCTV Camera logs (for owner dashboard)
CREATE TABLE IF NOT EXISTS cctv_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  camera_id TEXT NOT NULL,
  camera_name TEXT NOT NULL,
  location TEXT NOT NULL,
  status TEXT CHECK (status IN ('online', 'offline', 'maintenance')) DEFAULT 'online',
  last_checked TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System notifications
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT CHECK (type IN ('info', 'warning', 'success', 'error')) DEFAULT 'info',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_members_user_id ON members(user_id);
CREATE INDEX idx_trainers_user_id ON trainers(user_id);
CREATE INDEX idx_attendance_member_date ON attendance(member_id, date);
CREATE INDEX idx_payments_member_id ON payments(member_id);
CREATE INDEX idx_messages_sender ON messages(sender_id);
CREATE INDEX idx_messages_receiver ON messages(receiver_id);
CREATE INDEX idx_workout_plans_member ON workout_plans(member_id);
CREATE INDEX idx_daily_logs_member_date ON daily_logs(member_id, log_date);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainers ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- RLS Policies

-- Profiles: Users can read all, but only update their own
CREATE POLICY "Public profiles are viewable by everyone" ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- Members: Members see their own, trainers see assigned, owners see all
CREATE POLICY "Members view own record" ON members FOR SELECT USING (
  auth.uid() = user_id OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Users can insert own member record" ON members FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own member record" ON members FOR UPDATE USING (
  auth.uid() = user_id OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner')
);

-- Trainers: All can view, only self can update
CREATE POLICY "Trainers viewable by all" ON trainers FOR SELECT USING (true);
CREATE POLICY "Users can insert own trainer record" ON trainers FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Trainers update own record" ON trainers FOR UPDATE USING (auth.uid() = user_id);

-- Payments: Members see own, owner sees all
CREATE POLICY "Payment access" ON payments FOR SELECT USING (
  EXISTS (SELECT 1 FROM members WHERE id = payments.member_id AND user_id = auth.uid()) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'owner')
);
CREATE POLICY "Owners and trainers insert payments" ON payments FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

-- Attendance: Member sees own, trainer/owner see all, trainer/owner can insert
CREATE POLICY "Attendance access" ON attendance FOR SELECT USING (
  EXISTS (SELECT 1 FROM members WHERE id = attendance.member_id AND user_id = auth.uid()) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Trainers and owners insert attendance" ON attendance FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

-- Workout plans: member sees own, trainer/owner see & manage
CREATE POLICY "Workout plans access" ON workout_plans FOR SELECT USING (
  EXISTS (SELECT 1 FROM members WHERE id = workout_plans.member_id AND user_id = auth.uid()) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Trainers manage workout plans" ON workout_plans FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Trainers update workout plans" ON workout_plans FOR UPDATE USING (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);

-- Daily logs: member manages their own
CREATE POLICY "Members view own daily logs" ON daily_logs FOR SELECT USING (
  EXISTS (SELECT 1 FROM members WHERE id = daily_logs.member_id AND user_id = auth.uid()) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('owner', 'trainer'))
);
CREATE POLICY "Members insert own daily logs" ON daily_logs FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM members WHERE id = daily_logs.member_id AND user_id = auth.uid())
);
CREATE POLICY "Members update own daily logs" ON daily_logs FOR UPDATE USING (
  EXISTS (SELECT 1 FROM members WHERE id = daily_logs.member_id AND user_id = auth.uid())
);

-- Messages: Sender and receiver can access
CREATE POLICY "Users see own messages" ON messages FOR SELECT USING (
  sender_id = auth.uid() OR receiver_id = auth.uid()
);
CREATE POLICY "Users can send messages" ON messages FOR INSERT WITH CHECK (
  sender_id = auth.uid()
);

-- Notifications: Users see their own
CREATE POLICY "Users see own notifications" ON notifications FOR SELECT USING (user_id = auth.uid());
CREATE POLICY "System can insert notifications" ON notifications FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- ============================================================
-- AUTO-PROFILE CREATION (fixes signup/login flow)
-- ============================================================
-- When email confirmation is required, the client has NO active
-- session in between auth.signUp() and the user clicking the
-- verification link — so any client-side INSERT into profiles/
-- members/trainers right after signUp() is rejected by RLS
-- (auth.uid() is null). This trigger creates those rows on the
-- server side (SECURITY DEFINER bypasses RLS) the moment the
-- user is created in auth.users, so the profile always exists
-- by the time they verify their email and sign in.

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

-- Functions for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_members_updated_at BEFORE UPDATE ON members FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_trainers_updated_at BEFORE UPDATE ON trainers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_workout_plans_updated_at BEFORE UPDATE ON workout_plans FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
