-- IXON Academy: Phase 0 Foundation Schema
-- Run this in Supabase SQL Editor (https://supabase.com/dashboard/project/hviuachrespibfnsenjm/sql)

-- ============================================
-- 1. GAMES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.games (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  title text NOT NULL,
  slug text UNIQUE NOT NULL,
  status text DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at timestamptz DEFAULT now()
);

-- Seed: MLBB
INSERT INTO public.games (title, slug) VALUES ('Mobile Legends: Bang Bang', 'mlbb')
ON CONFLICT (slug) DO NOTHING;

-- ============================================
-- 2. PROFILES TABLE (extends auth.users)
-- ============================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nama_asli text,
  phone text,
  nickname text,
  role text DEFAULT 'user' CHECK (role IN ('user', 'coach', 'scouting', 'admin')),
  game_id uuid REFERENCES public.games(id),
  game_rank text,
  game_role text,
  hero_pool text[] DEFAULT '{}',
  location text,
  avatar_url text,
  talent_score numeric DEFAULT 0,
  skill_score numeric DEFAULT 0,
  mindset_score numeric DEFAULT 0,
  commitment_score numeric DEFAULT 0,
  macro_score numeric DEFAULT 0,
  micro_score numeric DEFAULT 0,
  farming_score numeric DEFAULT 0,
  teamfight_score numeric DEFAULT 0,
  map_awareness_score numeric DEFAULT 0,
  level integer DEFAULT 1,
  xp integer DEFAULT 0,
  streak_days integer DEFAULT 0,
  onboarding_complete boolean DEFAULT false,
  goals text[] DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 3. SUBSCRIPTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.subscriptions (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  tier text DEFAULT 'Free' CHECK (tier IN ('Free', 'Silver', 'Gold', 'Platinum')),
  start_date timestamptz DEFAULT now(),
  end_date timestamptz,
  status text DEFAULT 'active' CHECK (status IN ('active', 'expired', 'cancelled')),
  payment_method text,
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- 4. TRIGGERS
-- ============================================

-- Auto-create profile + Free subscription on new user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
DECLARE
  default_game_id uuid;
BEGIN
  -- Get MLBB game id
  SELECT id INTO default_game_id FROM public.games WHERE slug = 'mlbb' LIMIT 1;

  -- Create profile
  INSERT INTO public.profiles (id, nama_asli, phone, game_id)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'nama_asli', ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    default_game_id
  );

  -- Create Free subscription
  INSERT INTO public.subscriptions (user_id, tier, status)
  VALUES (NEW.id, 'Free', 'active');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop trigger if exists, then create
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

-- ============================================
-- 5. RLS POLICIES
-- ============================================

-- Enable RLS
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

-- Games: everyone can read
DROP POLICY IF EXISTS "Games are viewable by everyone" ON public.games;
CREATE POLICY "Games are viewable by everyone" ON public.games
  FOR SELECT USING (true);

-- Profiles: everyone can read, only own can update/insert
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Profiles are viewable by everyone" ON public.profiles
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
CREATE POLICY "Users can insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Subscriptions: only own can read/insert
DROP POLICY IF EXISTS "Users can view own subscriptions" ON public.subscriptions;
CREATE POLICY "Users can view own subscriptions" ON public.subscriptions
  FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own subscriptions" ON public.subscriptions;
CREATE POLICY "Users can insert own subscriptions" ON public.subscriptions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================
-- 6. REALTIME PUBLICATION
-- ============================================
ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
ALTER PUBLICATION supabase_realtime ADD TABLE public.subscriptions;
