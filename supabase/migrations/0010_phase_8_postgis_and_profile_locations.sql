-- Phase 8: PostGIS, private.profile_locations, discovery_radius_km, and upsert_my_location

CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS private.profile_locations (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  location public.geography(Point, 4326) NOT NULL,
  accuracy_meters double precision CHECK (
    accuracy_meters IS NULL OR (accuracy_meters >= 0 AND accuracy_meters <= 500)
  ),
  updated_at timestamptz NOT NULL DEFAULT pg_catalog.now()
);

CREATE INDEX IF NOT EXISTS idx_profile_locations_gist
  ON private.profile_locations USING GIST (location);

REVOKE ALL ON TABLE private.profile_locations FROM PUBLIC, anon, authenticated;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS discovery_radius_km integer NOT NULL DEFAULT 25
  CHECK (discovery_radius_km >= 1 AND discovery_radius_km <= 100);

CREATE OR REPLACE FUNCTION public.upsert_my_location(
  p_lat double precision,
  p_lng double precision,
  p_accuracy_meters double precision DEFAULT NULL
)
RETURNS timestamptz
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_now timestamptz := pg_catalog.now();
  v_existing_updated_at timestamptz;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTHENTICATION_REQUIRED' USING ERRCODE = '42501';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM auth.users u
    WHERE u.id = v_uid
      AND u.email_confirmed_at IS NOT NULL
      AND u.deleted_at IS NULL
      AND (u.banned_until IS NULL OR u.banned_until <= v_now)
  ) THEN
    RAISE EXCEPTION 'ACCOUNT_INELIGIBLE' USING ERRCODE = '42501';
  END IF;

  IF p_lat IS NULL OR p_lng IS NULL
     OR p_lat = 'NaN'::double precision OR p_lng = 'NaN'::double precision
     OR p_lat IN ('Infinity'::double precision, '-Infinity'::double precision)
     OR p_lng IN ('Infinity'::double precision, '-Infinity'::double precision)
     OR p_lat < -90 OR p_lat > 90
     OR p_lng < -180 OR p_lng > 180 THEN
    RAISE EXCEPTION 'INVALID_COORDINATES' USING ERRCODE = '22023';
  END IF;

  IF p_accuracy_meters IS NOT NULL AND (
     p_accuracy_meters = 'NaN'::double precision
     OR p_accuracy_meters IN ('Infinity'::double precision, '-Infinity'::double precision)
     OR p_accuracy_meters < 0
     OR p_accuracy_meters > 500
  ) THEN
    RAISE EXCEPTION 'INACCURATE_LOCATION' USING ERRCODE = '22023';
  END IF;

  SELECT pl.updated_at INTO v_existing_updated_at
  FROM private.profile_locations pl
  WHERE pl.user_id = v_uid;

  -- Server-side rate limit: minimum 60 seconds between location writes.
  IF v_existing_updated_at IS NOT NULL
     AND v_existing_updated_at > (v_now - interval '60 seconds') THEN
    RETURN v_existing_updated_at;
  END IF;

  INSERT INTO private.profile_locations (user_id, location, accuracy_meters, updated_at)
  VALUES (
    v_uid,
    public.ST_SetSRID(public.ST_MakePoint(p_lng, p_lat), 4326)::public.geography,
    p_accuracy_meters,
    v_now
  )
  ON CONFLICT (user_id) DO UPDATE
  SET location = EXCLUDED.location,
      accuracy_meters = EXCLUDED.accuracy_meters,
      updated_at = EXCLUDED.updated_at;

  RETURN v_now;
END;
$$;

ALTER FUNCTION public.upsert_my_location(double precision, double precision, double precision) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.upsert_my_location(double precision, double precision, double precision) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.upsert_my_location(double precision, double precision, double precision) FROM anon;
GRANT EXECUTE ON FUNCTION public.upsert_my_location(double precision, double precision, double precision) TO authenticated;
