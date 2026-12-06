-- Phase 5 Security Remediation: SEC-01, SEC-02, SEC-03
-- 1. SEC-01: Remove direct community SELECT on public.profiles (which exposed birth_date & hidden gender).
-- 2. SEC-03: Preserve existing-match profile visibility even when Discovery is paused.
-- 3. SEC-02: Remove direct authenticated INSERT on storage.objects (profile-photos) so uploads must
--    go through the EXIF/GPS-stripping profile-photos Edge Function.

CREATE OR REPLACE FUNCTION public.get_community_profiles(
  p_ids uuid[] DEFAULT NULL,
  p_limit int DEFAULT 40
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
    AND public.is_at_least_18(p.birth_date)
    AND u.email_confirmed_at IS NOT NULL
    AND u.deleted_at IS NULL
    AND (u.banned_until IS NULL OR u.banned_until <= pg_catalog.now())
    AND NOT private.is_blocked_between(auth.uid(), p.id)
    AND (
      p_ids IS NULL
      OR (pg_catalog.cardinality(p_ids) <= 100 AND p.id = ANY(p_ids))
    )
    AND (
      p.is_discovery_enabled = true
      OR EXISTS (
        SELECT 1
        FROM public.matches m
        WHERE (m.user_a = auth.uid() AND m.user_b = p.id)
           OR (m.user_b = auth.uid() AND m.user_a = p.id)
      )
    )
  ORDER BY p.id
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
$$;

ALTER FUNCTION public.get_community_profiles(uuid[], int) OWNER TO postgres;

REVOKE ALL ON FUNCTION public.get_community_profiles(uuid[], int) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_community_profiles(uuid[], int) TO authenticated;

-- SEC-01 & SEC-03: Restrict direct SELECT on public.profiles to owner only.
DROP POLICY IF EXISTS "profiles_select_community" ON public.profiles;

-- SEC-02: Block direct Storage INSERT into profile-photos (force EXIF-stripping Edge Function).
DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;
