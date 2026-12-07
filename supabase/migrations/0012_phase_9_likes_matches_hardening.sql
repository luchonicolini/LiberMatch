-- Phase 9: Likes, Matches & Connections Hardening (SWIPE-01 + get_incoming_likes)

CREATE OR REPLACE FUNCTION public.record_swipe(
  p_target_id uuid,
  p_decision text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor_id uuid := auth.uid();
  v_now timestamptz := pg_catalog.now();
  v_match_id uuid;
  v_user_a uuid;
  v_user_b uuid;
BEGIN
  IF v_actor_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required.';
  END IF;

  IF NOT private.is_eligible_adult_user(v_actor_id) THEN
    RAISE EXCEPTION 'User is not eligible (18+ and onboarding required).';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM auth.users cu
    WHERE cu.id = v_actor_id
      AND cu.email_confirmed_at IS NOT NULL
      AND cu.deleted_at IS NULL
      AND (cu.banned_until IS NULL OR cu.banned_until <= v_now)
  ) THEN
    RAISE EXCEPTION 'Caller account is not eligible.';
  END IF;

  IF v_actor_id = p_target_id THEN
    RAISE EXCEPTION 'Cannot swipe on own profile.';
  END IF;

  IF p_decision NOT IN ('like', 'pass') THEN
    RAISE EXCEPTION 'Invalid swipe decision.';
  END IF;

  IF NOT private.is_eligible_adult_user(p_target_id) THEN
    RAISE EXCEPTION 'Target profile is not eligible.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM auth.users tu
    WHERE tu.id = p_target_id
      AND tu.email_confirmed_at IS NOT NULL
      AND tu.deleted_at IS NULL
      AND (tu.banned_until IS NULL OR tu.banned_until <= v_now)
  ) THEN
    RAISE EXCEPTION 'Target account is not eligible.';
  END IF;

  IF private.is_blocked_between(v_actor_id, p_target_id) THEN
    RAISE EXCEPTION 'Interaction not permitted.';
  END IF;

  INSERT INTO public.swipes (actor_id, target_id, decision)
  VALUES (v_actor_id, p_target_id, p_decision)
  ON CONFLICT (actor_id, target_id)
  DO UPDATE SET decision = EXCLUDED.decision, created_at = v_now;

  IF p_decision = 'like' AND EXISTS (
    SELECT 1
    FROM public.swipes s
    WHERE s.actor_id = p_target_id
      AND s.target_id = v_actor_id
      AND s.decision = 'like'
  ) THEN
    v_user_a := LEAST(v_actor_id, p_target_id);
    v_user_b := GREATEST(v_actor_id, p_target_id);

    INSERT INTO public.matches (user_a, user_b)
    VALUES (v_user_a, v_user_b)
    ON CONFLICT (user_a, user_b) DO NOTHING
    RETURNING id INTO v_match_id;

    IF v_match_id IS NULL THEN
      SELECT m.id INTO v_match_id
      FROM public.matches m
      WHERE m.user_a = v_user_a AND m.user_b = v_user_b;
    END IF;
  END IF;

  RETURN v_match_id;
END;
$$;

ALTER FUNCTION public.record_swipe(uuid, text) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.record_swipe(uuid, text) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.record_swipe(uuid, text) FROM anon;
GRANT EXECUTE ON FUNCTION public.record_swipe(uuid, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.get_incoming_likes(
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
  FROM public.swipes s
  JOIN public.profiles p ON p.id = s.actor_id
  JOIN auth.users u ON u.id = p.id
  WHERE auth.uid() IS NOT NULL
    AND private.is_eligible_adult_user(auth.uid())
    AND EXISTS (
      SELECT 1 FROM auth.users cu
      WHERE cu.id = auth.uid()
        AND cu.email_confirmed_at IS NOT NULL
        AND cu.deleted_at IS NULL
        AND (cu.banned_until IS NULL OR cu.banned_until <= pg_catalog.now())
    )
    AND s.target_id = auth.uid()
    AND s.decision = 'like'
    AND p.id <> auth.uid()
    AND p.is_onboarding_complete = true
    AND p.is_discovery_enabled = true
    AND public.is_at_least_18(p.birth_date)
    AND u.email_confirmed_at IS NOT NULL
    AND u.deleted_at IS NULL
    AND (u.banned_until IS NULL OR u.banned_until <= pg_catalog.now())
    AND NOT private.is_blocked_between(auth.uid(), p.id)
    AND NOT EXISTS (
      SELECT 1 FROM public.swipes my_s
      WHERE my_s.actor_id = auth.uid() AND my_s.target_id = p.id
    )
    AND NOT EXISTS (
      SELECT 1 FROM public.matches m
      WHERE (m.user_a = auth.uid() AND m.user_b = p.id)
         OR (m.user_b = auth.uid() AND m.user_a = p.id)
    )
    AND (p_after_id IS NULL OR p.id > p_after_id)
  ORDER BY p.id
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
$$;

ALTER FUNCTION public.get_incoming_likes(int, uuid) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.get_incoming_likes(int, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.get_incoming_likes(int, uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.get_incoming_likes(int, uuid) TO authenticated;
