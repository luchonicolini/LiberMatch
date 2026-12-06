# LiberMatch — Phase 5: Security Remediation Pre-Approval Review

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**Target Migration:** `0007_security_rls_and_storage_hardening.sql` (not yet created or applied)  
**Status:** **READY FOR APPROVAL**

---

## 1. Migration Review (Execution Order)

1. **`CREATE OR REPLACE FUNCTION public.get_community_profiles(p_ids uuid[] DEFAULT NULL, p_limit int DEFAULT 40)`**
   - **Behavior:** `SECURITY DEFINER`, `STABLE`, `SET search_path = public, private`.
   - **Auth & Eligibility:** Requires `auth.uid() IS NOT NULL` and `private.is_eligible_adult_user(auth.uid())`.
   - **Privacy:** Computes `age` from `birth_date` (never returns `birth_date`), masks `gender` with `CASE WHEN p.show_gender_on_profile THEN p.gender ELSE NULL END`.
   - **Access:** Returns profiles where `(is_onboarding_complete = true AND is_discovery_enabled = true AND is_at_least_18(birth_date))` **OR** an active `matches` row exists with `auth.uid()`, excluding `auth.uid()` and `private.is_blocked_between(auth.uid(), p.id)`.
   - **Limit:** Enforces `LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100)`.
   - **Grants:** `REVOKE ALL ... FROM PUBLIC; GRANT EXECUTE ... TO authenticated;`.
2. **`DROP POLICY IF EXISTS "profiles_select_community" ON public.profiles;`**
   - **Behavior:** Direct `SELECT` on `public.profiles` becomes restricted to `auth.uid() = id` (`profiles_select_own`).
   - **Dependency:** Flutter client (`SupabaseDiscoveryRepository`, `SupabaseConnectionsRepository`) **must** be updated to call `get_community_profiles` before or at the same time as dropping `profiles_select_community`.
3. **`DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;`**
   - **Behavior:** Blocks direct client `INSERT` into `profile-photos` bucket; all uploads must go through `profile-photos` Edge Function (which validates JWT, 18+ eligibility, magic bytes, and strips EXIF/GPS/XMP).

---

## 2. Authorization Matrix

| Caller | Own Profile | Discovery Profile | Matched Profile (Discovery Paused) | Blocked User | `birth_date` / Hidden `gender` | Direct Storage `INSERT` |
|---|---|---|---|---|---|---|
| `anon` | Denied | Denied | Denied | Denied | Denied | Denied |
| `authenticated` (<18) | Own only | Denied | Denied | Denied | Denied | Denied |
| `authenticated` (18+) | Full | Allowed (RPC) | Allowed (RPC) | Denied | **Never exposed** | **Denied** (Edge Fn only) |

---

## 3. Flutter Integration Impact
- [supabase_discovery_repository.dart](file:///c:/Users/luciano/Downloads/Libertarios-app/lib/features/discovery/data/repositories/supabase_discovery_repository.dart): Replace `.from('profiles').select(...)` with `.rpc('get_community_profiles', params: {'p_limit': 40})`.
- [supabase_connections_repository.dart](file:///c:/Users/luciano/Downloads/Libertarios-app/lib/features/connections/data/supabase_connections_repository.dart): Replace `.from('profiles').select(...).inFilter('id', partnerIds)` with `.rpc('get_community_profiles', params: {'p_ids': partnerIds})`.
- `SupabaseProfilePhotosRepository`: Already uses `profile-photos` Edge Function for uploads; no direct Storage `INSERT` fallback exists.

---

## 4. Regression Test Plan & Rollback
- **Tests:** Verify `anon` returns 0 rows, User A cannot read User B's `birth_date` or hidden `gender`, User A can still see User B in `matches` when User B sets `is_discovery_enabled = false`, blocked users return 0 rows, and direct `storage.objects` `INSERT` into `profile-photos` fails with RLS violation.
- **Rollback:** Re-create `profiles_select_community` and `storage_profile_photos_insert_own` from `0002_rls_policies.sql` / `0003_storage_and_rpcs.sql` and `DROP FUNCTION public.get_community_profiles(uuid[], int);`.

---

## 5. Final Status
**READY FOR APPROVAL** — Recommend applying `get_community_profiles` first, updating the 2 Flutter repositories, and then dropping `profiles_select_community` and `storage_profile_photos_insert_own`.

---

## 6. Finalized `get_community_profiles` Design (`age_years`, No `birth_date`)

### Exact SQL Function Definition
```sql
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
SET search_path = public, private
AS $$
  SELECT
    p.id,
    p.display_name,
    date_part(
      'year',
      age((now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date, p.birth_date)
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
  WHERE auth.uid() IS NOT NULL
    AND private.is_eligible_adult_user(auth.uid())
    AND p.id <> auth.uid()
    AND NOT private.is_blocked_between(auth.uid(), p.id)
    AND (p_ids IS NULL OR p.id = ANY(p_ids))
    AND (
      (
        p.is_onboarding_complete = true
        AND p.is_discovery_enabled = true
        AND public.is_at_least_18(p.birth_date)
      )
      OR EXISTS (
        SELECT 1
        FROM public.matches m
        WHERE (m.user_a = auth.uid() AND m.user_b = p.id)
           OR (m.user_b = auth.uid() AND m.user_a = p.id)
      )
    )
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
$$;

REVOKE ALL ON FUNCTION public.get_community_profiles(uuid[], int) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_community_profiles(uuid[], int) TO authenticated;
```

### Flutter Compatibility Changes Required
- `SupabaseDiscoveryRepository.mapRowToDiscoveryProfile`: Read `age_years` (`row['age_years'] as int?`) instead of `row['birth_date']`, and verify `ageYears >= 18` instead of `AccessState.isAtLeast18(birthDate)`.
- `SupabaseDiscoveryRepository.fetchProfiles`: Call `_client.rpc('get_community_profiles', params: {'p_limit': 40})`.
- `SupabaseConnectionsRepository.fetchMatches`: Call `_client.rpc('get_community_profiles', params: {'p_ids': partnerIds.toList()})` (only when `partnerIds.isNotEmpty`).

### Final Status
**READY FOR APPROVAL** — Awaiting explicit approval to create `0007_security_rls_and_storage_hardening.sql`, apply it on staging `vvdlyaczgthxrpjdywax`, and update the two Flutter repositories.

---

## 7. Final `SECURITY DEFINER` Hardening (`SET search_path = ''`)

### Why `SET search_path = ''`
Setting `search_path = ''` on a `SECURITY DEFINER` function prevents any object-shadowing attack (where a user with `CREATE` privileges in an included schema creates a rogue function/table with the same name). Every object is explicitly schema-qualified (`auth.uid()`, `public.profiles`, `public.matches`, `private.is_eligible_adult_user(...)`, `private.is_blocked_between(...)`, `public.is_at_least_18(...)`, `pg_catalog.date_part(...)`, `pg_catalog.age(...)`, `pg_catalog.now()`).

### Final Migration SQL (`0007_security_rls_and_storage_hardening.sql`)
```sql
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
  WHERE auth.uid() IS NOT NULL
    AND private.is_eligible_adult_user(auth.uid())
    AND p.id <> auth.uid()
    AND NOT private.is_blocked_between(auth.uid(), p.id)
    AND (p_ids IS NULL OR p.id = ANY(p_ids))
    AND (
      (
        p.is_onboarding_complete = true
        AND p.is_discovery_enabled = true
        AND public.is_at_least_18(p.birth_date)
      )
      OR EXISTS (
        SELECT 1
        FROM public.matches m
        WHERE (m.user_a = auth.uid() AND m.user_b = p.id)
           OR (m.user_b = auth.uid() AND m.user_a = p.id)
      )
    )
  LIMIT LEAST(GREATEST(COALESCE(p_limit, 40), 1), 100);
$$;

REVOKE ALL ON FUNCTION public.get_community_profiles(uuid[], int) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_community_profiles(uuid[], int) TO authenticated;

DROP POLICY IF EXISTS "profiles_select_community" ON public.profiles;
DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;
```

### Readiness Status
**READY FOR APPROVAL** — Awaiting your explicit approval to execute on staging `vvdlyaczgthxrpjdywax` and update the Flutter repositories.
