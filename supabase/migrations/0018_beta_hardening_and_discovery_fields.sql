-- Beta hardening: revoke anon on get_blocked_users, index messages.sender_id,
-- consolidate duplicate SELECT RLS policies, and expose zodiac_sign / children_preference
-- in get_discovery_profiles.

REVOKE EXECUTE ON FUNCTION public.get_blocked_users() FROM anon;

CREATE INDEX IF NOT EXISTS idx_messages_sender_id
  ON public.messages (sender_id);

DROP POLICY IF EXISTS photos_select_own ON public.profile_photos;
DROP POLICY IF EXISTS photos_select_approved_community ON public.profile_photos;
CREATE POLICY photos_select_authenticated
  ON public.profile_photos FOR SELECT
  TO authenticated
  USING (
    ((SELECT auth.uid()) = user_id)
    OR (
      (SELECT auth.uid()) <> user_id
      AND moderation_status = 'approved'
      AND private.is_eligible_adult_user((SELECT auth.uid()))
      AND NOT private.is_blocked_between((SELECT auth.uid()), user_id)
    )
  );

DROP POLICY IF EXISTS affinity_select_own ON public.profile_political_affinity;
DROP POLICY IF EXISTS affinity_select_visible_community ON public.profile_political_affinity;
CREATE POLICY affinity_select_authenticated
  ON public.profile_political_affinity FOR SELECT
  TO authenticated
  USING (
    ((SELECT auth.uid()) = user_id)
    OR (
      (SELECT auth.uid()) <> user_id
      AND consent_granted = true
      AND is_visible = true
      AND private.is_eligible_adult_user((SELECT auth.uid()))
      AND NOT private.is_blocked_between((SELECT auth.uid()), user_id)
    )
  );

DROP FUNCTION IF EXISTS public.get_discovery_profiles(boolean, int, double precision, uuid, timestamptz, int);

CREATE OR REPLACE FUNCTION public.get_discovery_profiles(
  p_verified_only boolean DEFAULT false,
  p_limit int DEFAULT 40,
  p_after_distance_m double precision DEFAULT NULL,
  p_after_id uuid DEFAULT NULL,
  p_location_updated_at timestamptz DEFAULT NULL,
  p_radius_km int DEFAULT NULL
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
  children_preference text,
  zodiac_sign text,
  prompt_question text,
  prompt_answer text,
  intentions text[],
  interests text[],
  is_verified boolean,
  is_founder_gold boolean,
  founder_gold_visible boolean,
  gender text
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_now timestamptz := pg_catalog.now();
  v_caller_loc public.geography(Point, 4326);
  v_caller_loc_updated_at timestamptz;
  v_radius_km int;
BEGIN
  IF v_uid IS NULL THEN
    RETURN;
  END IF;

  IF NOT private.is_eligible_adult_user(v_uid) THEN
    RETURN;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM auth.users cu
    WHERE cu.id = v_uid
      AND cu.email_confirmed_at IS NOT NULL
      AND cu.deleted_at IS NULL
      AND (cu.banned_until IS NULL OR cu.banned_until <= v_now)
  ) THEN
    RETURN;
  END IF;

  SELECT p.discovery_radius_km INTO v_radius_km
  FROM public.profiles p
  WHERE p.id = v_uid;

  v_radius_km := LEAST(GREATEST(COALESCE(v_radius_km, 25), 1), 100);

  SELECT pl.location, pl.updated_at
  INTO v_caller_loc, v_caller_loc_updated_at
  FROM private.profile_locations pl
  WHERE pl.user_id = v_uid
    AND pl.updated_at >= (v_now - interval '24 hours');

  IF v_caller_loc IS NULL THEN
    RETURN;
  END IF;

  IF p_after_id IS NOT NULL THEN
    IF p_after_distance_m IS NULL
       OR p_after_distance_m = 'NaN'::double precision
       OR p_after_distance_m IN ('Infinity'::double precision, '-Infinity'::double precision)
       OR p_after_distance_m < 0 THEN
      RAISE EXCEPTION 'INVALID_DISCOVERY_CURSOR' USING ERRCODE = '22023';
    END IF;

    IF p_location_updated_at IS DISTINCT FROM v_caller_loc_updated_at
       OR p_radius_km IS DISTINCT FROM v_radius_km THEN
      RAISE EXCEPTION 'STALE_DISCOVERY_CURSOR' USING ERRCODE = 'P0001';
    END IF;
  END IF;

  RETURN QUERY
  WITH ranked AS (
    SELECT
      p.id,
      p.display_name,
      pg_catalog.date_part(
        'year',
        pg_catalog.age(
          (v_now AT TIME ZONE 'America/Argentina/Buenos_Aires')::date,
          p.birth_date
        )
      )::int AS age_years,
      p.city,
      public.ST_Distance(v_caller_loc, tl.location) AS dist_m,
      p.bio,
      p.occupation,
      p.exercise_habit,
      p.pets_habit,
      p.drink_habit,
      p.smoke_habit,
      p.children_preference,
      p.zodiac_sign,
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
    JOIN private.profile_locations tl ON tl.user_id = p.id
    WHERE p.id <> v_uid
      AND p.is_onboarding_complete = true
      AND p.is_discovery_enabled = true
      AND public.is_at_least_18(p.birth_date)
      AND u.email_confirmed_at IS NOT NULL
      AND u.deleted_at IS NULL
      AND (u.banned_until IS NULL OR u.banned_until <= v_now)
      AND tl.updated_at >= (v_now - interval '24 hours')
      AND public.ST_DWithin(v_caller_loc, tl.location, v_radius_km * 1000.0)
      AND NOT private.is_blocked_between(v_uid, p.id)
      AND NOT EXISTS (
        SELECT 1
        FROM public.swipes s
        WHERE s.actor_id = v_uid
          AND s.target_id = p.id
      )
      AND (NOT COALESCE(p_verified_only, false) OR p.is_verified = true)
  )
  SELECT
    r.id,
    r.display_name,
    r.age_years,
    r.city,
    CASE
      WHEN r.dist_m < 5000 THEN 'under_5_km'
      WHEN r.dist_m < 10000 THEN 'five_to_10_km'
      WHEN r.dist_m < 25000 THEN 'ten_to_25_km'
      ELSE 'same_city'
    END AS distance_band,
    r.bio,
    r.occupation,
    r.exercise_habit,
    r.pets_habit,
    r.drink_habit,
    r.smoke_habit,
    r.children_preference,
    r.zodiac_sign,
    r.prompt_question,
    r.prompt_answer,
    r.intentions,
    r.interests,
    r.is_verified,
    r.is_founder_gold,
    r.founder_gold_visible,
    r.gender
  FROM ranked r
  WHERE (
    p_after_id IS NULL
    OR r.dist_m > p_after_distance_m
    OR (r.dist_m = p_after_distance_m AND r.id > p_after_id)
  )
  ORDER BY r.dist_m ASC, r.id ASC
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
END;
$$;

ALTER FUNCTION public.get_discovery_profiles(boolean, int, double precision, uuid, timestamptz, int) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.get_discovery_profiles(boolean, int, double precision, uuid, timestamptz, int) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.get_discovery_profiles(boolean, int, double precision, uuid, timestamptz, int) FROM anon;
GRANT EXECUTE ON FUNCTION public.get_discovery_profiles(boolean, int, double precision, uuid, timestamptz, int) TO authenticated;
