# LiberMatch — Phase 8: GEO-01 / GEO-02 Remediation Architecture Proposal

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `c1d07df`  
**Status:** `PROPOSAL READY` (planning-only; awaiting product-owner approval)

---

## 1. Executive Summary
This proposal resolves `GEO-01` (missing backend GPS persistence and proximity Discovery) and `GEO-02` (missing foreground refresh and staleness/accuracy handling) while preserving all Phase 5 & Phase 6 security guarantees.

---

## 2. Proposed Database Model (`0010_phase_8_postgis_and_profile_locations.sql`)
1. **Extension:** `CREATE EXTENSION IF NOT EXISTS postgis;`
2. **Private Table:** `public.profile_locations`:
   - `user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE`
   - `location geography(Point, 4326) NOT NULL`
   - `accuracy_meters double precision` (check `>= 0`)
   - `updated_at timestamptz NOT NULL DEFAULT now()`
3. **Spatial Index:** `CREATE INDEX idx_profile_locations_gist ON public.profile_locations USING GIST (location);`
4. **RLS:** `SELECT`, `INSERT`, `UPDATE`, `DELETE` restricted strictly to `auth.uid() = user_id`. No other user can ever query `profile_locations`.
5. **Update RPC:** `public.upsert_my_location(p_lat double precision, p_lng double precision, p_accuracy_meters double precision DEFAULT NULL)` (`SECURITY DEFINER`, `SET search_path = ''`, `OWNER TO postgres`, `REVOKE` from `PUBLIC`/`anon`, `GRANT` to `authenticated`), validating `p_lat BETWEEN -90 AND 90` and `p_lng BETWEEN -180 AND 180`.

---

## 3. Discovery Integration & Pagination (`0011_phase_8_discovery_geo_ranking.sql`)
- `get_discovery_profiles` joins `public.profile_locations` for `auth.uid()` (origin) and candidate `p.id` (`LEFT JOIN` so users without GPS still appear after nearby users, or filtered by `p_max_distance_km` when set).
- **Privacy:** Never returns `latitude`, `longitude`, or exact meters; computes coarse `distance_band` (`under_5_km`, `five_to_10_km`, `ten_to_25_km`, `same_city`).
- **Pagination:** Keyset cursor `(p_after_distance_m double precision DEFAULT NULL, p_after_id uuid DEFAULT NULL)` with `ORDER BY distance_m ASC NULLS LAST, p.id ASC`.
- **Phase 5/6 Parity:** Preserves `email_confirmed_at`, `deleted_at`, `banned_until`, `is_eligible_adult_user`, `is_blocked_between`, `swipes` exclusion, `p_verified_only`, `age_years`, and `show_gender_on_profile`.

---

## 4. Flutter Lifecycle (`GEO-02`)
- Capture `position.accuracy` in `DeviceLocationSuccess`.
- Call `upsert_my_location` after onboarding location detection and on Discovery open when `updated_at` > 15–30 minutes and permission is already granted (no background tracking).
- Clear/invalidate location state on `signOut()`.

---

## 5. Rollback & Testing
- **Rollback:** `DROP FUNCTION` changes, `DROP TABLE public.profile_locations;`, restore `0009` `get_discovery_profiles`.
- **Tests:** Cross-user `profile_locations` denial, invalid lat/lng rejection, coarse `distance_band` only, `ON DELETE CASCADE` cleanup, and physical-device `SM A146M` permission grant/deny/revoke.

---

## 6. User-Controlled Discovery Radius (Product Decision)
- **Column:** `public.profiles.discovery_radius_km integer NOT NULL DEFAULT 25 CHECK (discovery_radius_km >= 1 AND discovery_radius_km <= 100)`
- **Server-Side Enforcement:** `get_discovery_profiles` reads the caller's persisted `discovery_radius_km` (never trusting an unbounded client parameter) and enforces `ST_DWithin(caller_loc.location, target_loc.location, discovery_radius_km * 1000.0)`.
- **Separation of Concerns:** `discovery_radius_km` (search filter, up to 100 km) is independent from the coarse `distance_band` displayed on candidate profiles.
- **UI Recommendation (Open for Approval):** Discrete selector `[5, 10, 25, 50, 100]` km or continuous `1–100 km` slider in `DiscoveryPreferencesSheet`; changing it persists `discovery_radius_km` and refreshes Discovery.

---

## 7. Confirmed Product Decisions (Discovery Radius)
- **Column:** `public.profiles.discovery_radius_km integer NOT NULL DEFAULT 25 CHECK (discovery_radius_km >= 1 AND discovery_radius_km <= 100)` — safe on `public.profiles` because Phase 5 dropped `profiles_select_community`, so `public.profiles` is owner-only (`auth.uid() = id`), and `get_community_profiles` / `get_discovery_profiles` never return `discovery_radius_km`.
- **UI Control:** Slider from **1 km** to **100 km** in **1 km increments** (`divisions: 99`, default **25 km**), displaying the selected value in `km`, with **no silent radius expansion** when results are empty.
- **Pagination Reset:** Changing `discovery_radius_km` or refreshing device location resets the Discovery keyset cursor (`afterDistanceM = null`, `afterId = null`) and fetches page 1 fresh, preventing duplicate/skipped profiles across pages.
- **Server-Side Filtering:** `ST_DWithin` is applied **before** `ORDER BY distance_m ASC NULLS LAST, p.id ASC` and `LIMIT`.

---

## 8. Security & Edge-Case Hardening (Final Review)

### 1. `private.profile_locations` (Not `public`)
- Place `profile_locations` in the **`private`** schema (`private.profile_locations`), which is **not exposed by PostgREST**.
- `REVOKE ALL ON TABLE private.profile_locations FROM PUBLIC, anon, authenticated;`
- Only `SECURITY DEFINER` RPCs (`upsert_my_location`, `get_discovery_profiles`) owned by `postgres` with `SET search_path = ''` access `private.profile_locations`.

### 2. Strict `INNER JOIN` (No `LEFT JOIN` Bypass)
- Both caller and candidate must have a valid `private.profile_locations` row (`INNER JOIN`).
- Callers without a valid location receive `0` rows; Flutter displays a clear permission/GPS-required state and never silently bypasses `discovery_radius_km`.

### 3. Coordinate & Accuracy Validation (`upsert_my_location`)
- Reject `NaN`/`Infinity` (`isfinite(p_lat) AND isfinite(p_lng)`), out-of-range coordinates (`p_lat BETWEEN -90 AND 90`, `p_lng BETWEEN -180 AND 180`), and invalid accuracy (`p_accuracy_meters IS NULL OR (isfinite(p_accuracy_meters) AND p_accuracy_meters >= 0 AND p_accuracy_meters <= 5000)`).
- Enforce `auth.uid() IS NOT NULL`, `email_confirmed_at IS NOT NULL`, `deleted_at IS NULL`, and `banned_until` check.

### 4. `get_discovery_profiles` Signature Replacement
- Because the keyset cursor changes from `(p_after_id uuid)` to `(p_after_distance_m double precision, p_after_id uuid)`, `0011` must `DROP FUNCTION IF EXISTS public.get_discovery_profiles(boolean, int, uuid);` before creating the new signature and re-applying `OWNER TO postgres`, `REVOKE ALL FROM PUBLIC, anon`, `GRANT EXECUTE TO authenticated`.

---

## 9. Final Architecture Validation (Freshness, Accuracy & Rate Limiting)

1. **24-Hour Freshness Policy:** `get_discovery_profiles` enforces `caller_loc.updated_at >= pg_catalog.now() - interval '24 hours'` and `target_loc.updated_at >= pg_catalog.now() - interval '24 hours'`. Stale locations are excluded; Flutter refreshes on Discovery open when local/last `updated_at` is > 30 minutes old.
2. **Accuracy Cap (`<= 2000 m`):** `upsert_my_location` rejects `accuracy_meters > 2000` (2 km), keeping coarse `under_5_km` bands meaningful while supporting urban `LocationAccuracy.medium`.
3. **Server-Side Rate Limiting:** `upsert_my_location` enforces a minimum 60-second interval (`WHERE updated_at < pg_catalog.now() - interval '60 seconds'` or no-op if recent), preventing direct RPC write-spam.
4. **Pagination & Dependencies:** No DB views/triggers depend on `get_discovery_profiles(boolean, int, uuid)`; `DROP FUNCTION` + `CREATE FUNCTION` is safe. Keyset `(p_after_distance_m, p_after_id)` is deterministic for static locations; radius/location changes reset the cursor to page 1.

---

## 10. Final Approval Gate (Accuracy, Server-Side Cursor & Migration Safety)

### A. Final Recommended Accuracy Policy (`<= 500 m`)
- Reject `accuracy_meters > 500` in `upsert_my_location`. With a 1 km minimum Discovery radius, 2,000 m uncertainty would exceed the search radius itself; 500 m keeps 1 km filtering and `under_5_km` bands meaningful.

### B. Server-Side Cursor Consistency (`STALE_DISCOVERY_CURSOR`)
- Pass `p_location_updated_at` and `p_radius_km` alongside `(p_after_distance_m, p_after_id)`.
- When `p_after_id IS NOT NULL`, `get_discovery_profiles` verifies `p_location_updated_at = caller_loc.updated_at AND p_radius_km = caller_profile.discovery_radius_km`; if either changed, it raises `STALE_DISCOVERY_CURSOR` so the client cannot paginate with a stale cursor.
- **Honest Limitation:** Candidate-side movement between pages is not snapshot-isolated (only caller-side location/radius is bound to the cursor).

### C. Migration Safety & Staging Verification Plan
- `DROP FUNCTION` + `CREATE FUNCTION` re-applies `OWNER TO postgres`, `SECURITY DEFINER`, `SET search_path = ''`, `REVOKE ALL FROM PUBLIC, anon`, `GRANT EXECUTE TO authenticated`, and all Phase 5/6 filters.
- **Staging Plan:** Verify `private.profile_locations` is inaccessible via PostgREST, test `upsert_my_location` bounds/rate-limit, test `1 km` vs `100 km` radius, test `STALE_DISCOVERY_CURSOR`, and run `flutter analyze` + `flutter test` (`131/131`).

---

## 11. Final Implementation Readiness Check

1. **GPS Accuracy Failure (`> 500 m`):** `upsert_my_location` rejects `accuracy_meters > 500` without touching any existing `private.profile_locations` row (`updated_at` preserved). Discovery continues using the prior valid location until its 24h TTL expires, after which Flutter shows a clear retry prompt without re-requesting OS permissions.
2. **Candidate Movement Between Pages:** Best-effort keyset pagination (not full snapshot isolation). If a candidate moves between page requests, Flutter deduplicates by `profile.id` on append; `get_discovery_profiles` rejects negative/`NaN`/`Infinity` `p_after_distance_m` and stale `(p_location_updated_at, p_radius_km)` cursors.
3. **Readiness:** **No blocking issues remain.** Ready for explicit authorization to implement `0010` + `0011` on staging `vvdlyaczgthxrpjdywax` and update Flutter.
