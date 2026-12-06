# LiberMatch — Phase 6: Backend & Data Model Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `fbe47a3` (with `0007` & `0008` applied on staging `vvdlyaczgthxrpjdywax`)

---

## 1. Current Architecture
8 `public.*` tables (`profiles`, `profile_political_affinity`, `profile_photos`, `swipes`, `matches`, `messages`, `blocks`, `reports`), all with `ON DELETE CASCADE` from `auth.users(id)` -> `public.profiles(id)`, 4 triggers (`trg_profiles_enforce_adult_age`, `trg_profiles_protect_server_flags`, `trg_profiles_touch_updated_at`, `trg_affinity_enforce_consent`), and 4 `SECURITY DEFINER` RPCs (`get_community_profiles`, `record_swipe`, `submit_report`, `mark_messages_read`).

---

## 2. Confirmed Issues

### `PERF-01` (Medium) — Client-side swipe & filter exclusion in Discovery
- **Location:** `lib/features/discovery/data/repositories/supabase_discovery_repository.dart:41-54`
- **Evidence:** Fetches `p_limit: 40` from `get_community_profiles`, then filters `swipedIds` and `verifiedOnly` in Dart.
- **Impact:** Once a user swipes on 40 profiles, Discovery returns empty even when unswiped eligible profiles exist.
- **Recommendation:** Exclude `swipes` (`NOT EXISTS (SELECT 1 FROM public.swipes s WHERE s.actor_id = auth.uid() AND s.target_id = p.id)`) server-side in a dedicated Discovery RPC/parameter. (Blocks beta/scale, not current dev.)

### `MOD-01` (Low) — Duplicate index on `public.matches`
- **Location:** `pg_indexes` on `public.matches`
- **Evidence:** `idx_matches_users` (`btree (user_a, user_b)`) duplicates `matches_user_a_user_b_key` (`UNIQUE (user_a, user_b)`).
- **Recommendation:** `DROP INDEX IF EXISTS public.idx_matches_users;` and add `CREATE INDEX idx_matches_user_b ON public.matches (user_b);` (`MOD-02`).

### `MOD-02` (Medium) — Missing index on `public.matches (user_b)`
- **Location:** `public.matches`
- **Impact:** Queries filtering `m.user_b = auth.uid()` cannot use the `(user_a, user_b)` leading-column index.
- **Recommendation:** Add `CREATE INDEX idx_matches_user_b ON public.matches (user_b);`.

### `MOD-03` (Medium) — Missing `CHECK` constraints on `profiles.gender` and `profiles.looking_for`
- **Location:** `public.profiles` (`0006_onboarding_profile_fields.sql`)
- **Impact:** Arbitrary strings can be written to `gender` / `looking_for` via direct API calls.
- **Recommendation:** Add `CHECK` constraints aligned with `OnboardingProfile` enums before beta.

### `MOD-04` (Medium) — `LikesController` is hardcoded demo data
- **Location:** `lib/features/likes/presentation/state/likes_controller.dart`
- **Impact:** Incoming likes and profile views are not persisted or queried from `public.swipes`.
- **Recommendation:** Implement server-side `get_incoming_likes` RPC before beta.

### `GEO-01` (High, Deferred to Phase 8) — No coordinate storage or PostGIS
- **Location:** `public.profiles` (`city`, `distance_band` only).
- **Recommendation:** Implement private `profile_locations` table + server-side distance RPC in Phase 8.

---

## 3. Prioritized Implementation Plan
1. **Before Beta (Database):** `DROP INDEX idx_matches_users`, `CREATE INDEX idx_matches_user_b`, add `CHECK` constraints for `gender`/`looking_for`, and exclude `swipes` server-side in Discovery.
2. **Phase 8 (Geolocation & Discovery):** Add `profile_locations` + server-side distance filtering/ranking.
3. **Before Beta (Likes):** Replace `LikesController` demo data with Supabase RPC.

---

## 4. Phase 6 Formal Audit Update (Post-Phase 5 Commit `a590ded`)
- **Confirmed:** All 6 findings (`PERF-01`, `MOD-01`, `MOD-02`, `MOD-03`, `MOD-04`, `GEO-01`) remain valid against `vvdlyaczgthxrpjdywax` after `0007` and `0008`.
- **Recommended Safe Next Batch (Awaiting Approval):**
  1. **Migration `0009` (Low-risk DB cleanup):** `DROP INDEX IF EXISTS public.idx_matches_users;` (`MOD-01`), `CREATE INDEX IF NOT EXISTS idx_matches_user_b ON public.matches (user_b);` (`MOD-02`), and add `CHECK` constraints for `profiles.gender` / `profiles.looking_for` (`MOD-03`).
  2. **Discovery Swipe Exclusion (`PERF-01`):** Add server-side `NOT EXISTS (SELECT 1 FROM public.swipes ...)` filtering in Discovery RPC.
  3. **Deferred:** `MOD-04` (`LikesController` -> Phase 9) and `GEO-01` (Geolocation -> Phase 8).

---

## 5. Proposed Migration `0009_phase_6_backend_data_model_hardening.sql` (Not Yet Applied)

```sql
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
```

### `PERF-01` Proposal (Discovery Server-Side Swipe & Verified Filtering)
- Add a dedicated `public.get_discovery_profiles(p_verified_only boolean DEFAULT false, p_limit int DEFAULT 40, p_after_id uuid DEFAULT NULL)` RPC (or optional `p_exclude_swiped boolean DEFAULT false` / `p_verified_only boolean DEFAULT false` on a Discovery-specific RPC) with `SET search_path = ''`, `OWNER TO postgres`, `REVOKE ALL FROM PUBLIC, anon`, `GRANT EXECUTE TO authenticated`:
  - Applies `NOT EXISTS (SELECT 1 FROM public.swipes s WHERE s.actor_id = auth.uid() AND s.target_id = p.id)` **before** `LIMIT`.
  - Applies `(NOT p_verified_only OR p.is_verified = true)` **before** `LIMIT`.
  - Supports keyset pagination (`p_after_id IS NULL OR p.id > p_after_id`) with `ORDER BY p.id`.
- **Flutter Change:** Update `SupabaseDiscoveryRepository.fetchProfiles` to call `get_discovery_profiles` instead of `get_community_profiles` + client-side `swipes` fetch. (`SupabaseConnectionsRepository` continues using `get_community_profiles`.)

---

## 6. Final `0009_phase_6_backend_data_model_hardening.sql` Technical Review

### Complete Proposed SQL
```sql
-- MOD-01: Remove redundant index
DROP INDEX IF EXISTS public.idx_matches_users;

-- MOD-02: Add index for matches.user_b
CREATE INDEX IF NOT EXISTS idx_matches_user_b ON public.matches (user_b);

-- MOD-03: CHECK constraints aligned with OnboardingProfile enums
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
```

### Rollback SQL
```sql
DROP FUNCTION IF EXISTS public.get_discovery_profiles(boolean, int, uuid);
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_looking_for_check;
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_gender_check;
DROP INDEX IF EXISTS public.idx_matches_user_b;
CREATE INDEX IF NOT EXISTS idx_matches_users ON public.matches (user_a, user_b);
```

### Flutter Contract
- `SupabaseDiscoveryRepository.fetchProfiles(DiscoveryPreferences preferences, {String? afterId})` calls `_client.rpc('get_discovery_profiles', params: {'p_verified_only': preferences.verifiedOnly, 'p_limit': 40, if (afterId != null) 'p_after_id': afterId})`.
- Next cursor is `profiles.last.id` when `rows.length == 40`; fewer than 40 rows means no more pages.

---

## 7. Phase 6 Implementation & Verification Results (`0009`)
- **Migration Applied:** `0009_phase_6_backend_data_model_hardening` applied to staging `vvdlyaczgthxrpjdywax` (`{"success":true}`).
- **Live SQL Verification (`ROLLBACK`):** `after_swipe_rows: 0` (`PASS` — swiped profile excluded server-side before `LIMIT`).
- **Flutter:** `dart format --set-exit-if-changed .` (`102 files, 0 changed`), `flutter analyze` (`0 issues`), `flutter test` (`131/131` passing — see final report).
- **Deferred:** `MOD-04` (`LikesController` -> Phase 9) and `GEO-01` (Geolocation -> Phase 8).
