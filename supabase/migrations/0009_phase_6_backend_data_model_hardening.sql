-- Phase 6 Remediation: MOD-01, MOD-02, MOD-03, PERF-01

-- MOD-01: Remove redundant index (matches_user_a_user_b_key already indexes (user_a, user_b))
DROP INDEX IF EXISTS public.idx_matches_users;

-- MOD-02: Add index for queries filtering by matches.user_b
CREATE INDEX IF NOT EXISTS idx_matches_user_b ON public.matches (user_b);

-- MOD-03: Add CHECK constraints aligned with OnboardingProfile enums
ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_gender_check
  CHECK (gender IS NULL OR gender = ANY (ARRAY['woman', 'man', 'trans', 'gay', 'nonBinary']));

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_looking_for_check
  CHECK (looking_for IS NULL OR looking_for <@ ARRAY['women', 'men', 'everyone']::text[]);

-- PERF-01: Server-side Discovery RPC with swipe & verifiedOnly exclusion before LIMIT + keyset pagination
CREATE OR REPLACE FUNCTION public.get_discovery_profiles(
  p_verified_only boolean DEFAULT false,
  p_limit int DEFAULT 40,
  p_after_id uuid DEFAULT NULL
)
RETURNS TABLE (
  id uuid,
  display_name text,
  age_years int,
  city text,
  distance_band text,
  bio text,
  occupation text,
  exercise_habit text,
  pets_habit text,
  drink_habit text,
  smoke_habit text,
  prompt_question text,
  prompt_answer text,
  intentions text[],
  interests text[],
  is_verified boolean,
  is_founder_gold boolean,
  founder_gold_visible boolean,
  gender text
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    p.id,
    p.display_name,
    pg_catalog.date_part(
      'year',
      pg_catalog.age(
        (pg_catalog.now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date,
        p.birth_date
      )
    )::int AS age_years,
    p.city,
    p.distance_band,
    p.bio,
    p.occupation,
    p.exercise_habit,
    p.pets_habit,
    p.drink_habit,
    p.smoke_habit,
    p.prompt_question,
    p.prompt_answer,
    p.intentions,
    p.interests,
    p.is_verified,
    p.is_founder_gold,
    p.founder_gold_visible,
    CASE WHEN p.show_gender_on_profile THEN p.gender ELSE NULL END AS gender
  FROM public.profiles p
  JOIN auth.users u ON u.id = p.id
  WHERE auth.uid() IS NOT NULL
    AND private.is_eligible_adult_user(auth.uid())
    AND EXISTS (
      SELECT 1
      FROM auth.users cu
      WHERE cu.id = auth.uid()
        AND cu.email_confirmed_at IS NOT NULL
        AND cu.deleted_at IS NULL
        AND (cu.banned_until IS NULL OR cu.banned_until <= pg_catalog.now())
    )
    AND p.id <> auth.uid()
    AND p.is_onboarding_complete = true
    AND p.is_discovery_enabled = true
    AND public.is_at_least_18(p.birth_date)
    AND u.email_confirmed_at IS NOT NULL
    AND u.deleted_at IS NULL
    AND (u.banned_until IS NULL OR u.banned_until <= pg_catalog.now())
    AND NOT private.is_blocked_between(auth.uid(), p.id)
    AND NOT EXISTS (
      SELECT 1
      FROM public.swipes s
      WHERE s.actor_id = auth.uid()
        AND s.target_id = p.id
    )
    AND (NOT COALESCE(p_verified_only, false) OR p.is_verified = true)
    AND (p_after_id IS NULL OR p.id > p_after_id)
  ORDER BY p.id
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
$$;

ALTER FUNCTION public.get_discovery_profiles(boolean, int, uuid) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.get_discovery_profiles(boolean, int, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.get_discovery_profiles(boolean, int, uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.get_discovery_profiles(boolean, int, uuid) TO authenticated;
