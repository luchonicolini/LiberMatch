# LiberMatch — Full System, Database & Authentication Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit` (branched from `main` preserving all uncommitted changes and `stash@{0}`)  
**Connected Supabase Project:** `vvdlyaczgthxrpjdywax` (`LiberMatch`, `sa-east-1`, PostgreSQL 17.12.0.002, `ACTIVE_HEALTHY`)  
**Physical Device Detected:** `SM A146M` (`R5CW42RVF4M`, `android-arm64`, Android 15 / API 35)

---

## 1. Executive Summary

LiberMatch has a well-structured Flutter foundation (Riverpod, GoRouter, editorial theme, Supabase repositories) and a solid initial PostgreSQL/RLS/Edge Function design in `supabase/`. However, **the application has not yet been verified end-to-end against a live Supabase backend**, and several **High** and **Medium** severity gaps exist between the UI, business logic, and database:

1. **No staging/production separation:** Only one active Supabase project (`vvdlyaczgthxrpjdywax`) exists, and `.env.local.json` points directly to it with `APP_ENV: development`.
2. **Row-level exposure of `birth_date` and `gender`:** `profiles_select_community` allows any eligible adult user to `SELECT *` from `profiles` for discovery-enabled users, exposing exact `birth_date` and `gender` even when `show_gender_on_profile = false`.
3. **Matches break when Discovery is disabled:** `profiles_select_community` requires `is_discovery_enabled = true`. If User A disables discovery, existing matches (User B) lose `SELECT` access to User A's profile in Connections/Chat.
4. **Direct Storage upload bypasses EXIF stripping:** `storage_profile_photos_insert_own` allows authenticated users to `INSERT` directly into `storage.objects` (`profile-photos`), bypassing the `profile-photos` Edge Function that strips EXIF/GPS metadata.
5. **Likes & Profile Views are hardcoded demo data:** `LikesController` returns an in-memory demo list (`Lucía`, `Martina`, `Julieta`), and `swipes_select_own` only allows `actor_id = auth.uid()`, so incoming likes are not wired to Supabase.
6. **Flutter static analysis & test runner:** `flutter analyze` has 1 warning (`unused_element_parameter` in `onboarding_page.dart:1847`). `flutter test` could not run in this sandboxed shell due to `WebSocketException: HTTP status code: 403` on `127.0.0.1`.

---

## 2. Environment & Git State

- **Git Branch:** `audit/full-system-audit` created from `main` without modifying uncommitted working tree changes or `stash@{0}` (`WIP on docs/mi-espacio-ia`).
- **Supabase Projects:**
  - `vvdlyaczgthxrpjdywax` (`LiberMatch`, `ACTIVE_HEALTHY`, `sa-east-1`) — currently empty of user data (`0` rows across all `public.*` tables).
  - `vwezcablnvretsudcvwb` (`Flutter-App`, `INACTIVE`, `sa-east-1`).
- **Recommendation:** Treat `vvdlyaczgthxrpjdywax` as **staging/development** (since it has 0 user rows) and create a separate production project before launch, or create a dedicated `LiberMatch-staging` project.

---

## 3. Flutter Application Audit

| Feature | Status | Notes |
|---|---|---|
| Navigation & Route Protection | Implemented, not verified live | `app_router.dart` guards auth, 18+ gate, and onboarding; falls back to open preview when Supabase config is absent. |
| Email Login / Register / Logout | Implemented, not verified live | `SupabaseAuthRepository` + `AccessController` handle `signInWithEmail`, `signUpWithEmail`, `signOut`. |
| Email Confirmation & Resend | Implemented, not verified live | `EmailConfirmationPage` + `resendConfirmationEmail` implemented. |
| Forgot / Reset Password | Implemented, not verified live | `ForgotPasswordPage`, `ResetPasswordPage`, `AuthChangeEvent.passwordRecovery` wired. |
| Google Authentication | Implemented, not verified live | Uses `google_sign_in` + `GOOGLE_WEB_CLIENT_ID` from `.env.local.json`. |
| Session Persistence & Restart | Implemented, not verified live | Relies on `supabase_flutter` session persistence + `hydrateFromBackend()`. |
| Deep Links & Auth Callbacks | Implemented, not verified live | `libermatch://login-callback` configured; needs physical device verification. |
| Onboarding (11 steps) | Implemented, not verified live | `onboarding_page.dart` has 1 analyzer warning (`unused_element_parameter` at line 1847). |
| Profile Edit & Photos | Implemented, not verified live | Uses `profile-photos` Edge Function for upload/signed URLs. |
| Discovery & Swipes | Implemented, not verified live | `SupabaseDiscoveryRepository` queries `profiles` and calls `record_swipe` RPC. |
| Likes & Profile Views | **Partially implemented (Mocked)** | `LikesController` uses hardcoded demo profiles; no backend query for incoming likes. |
| Mutual Matches & Private Chat | Implemented, not verified live | `SupabaseConnectionsRepository` queries `matches`, `messages`, `mark_messages_read` RPC, and Realtime. |
| Blocking & Reporting | Implemented, not verified live | `SupabaseSafetyRepository` upserts `blocks` and calls `submit_report` RPC. |
| Account Deletion | Implemented, not verified live | Calls `delete-account` Edge Function. |

---

## 4. Supabase Database, RLS, Storage & Edge Functions Audit

### Migrations & Schema
Applied migrations on `vvdlyaczgthxrpjdywax`:
- `20261202013515` `initial_schema`
- `20261202013537` `rls_policies`
- `20261202013600` `storage_and_rpcs`
- `20261202015208` `chat_realtime_and_read`
- `20261202053527` `0006_onboarding_profile_fields`

All 8 `public.*` tables (`profiles`, `profile_political_affinity`, `profile_photos`, `swipes`, `matches`, `messages`, `blocks`, `reports`) have **RLS enabled** and **0 rows**.

### Storage Buckets
- `profile-photos`: `public = false`, `file_size_limit = 5MB`, `allowed_mime_types = [image/jpeg, image/png, image/webp]`.
- `verification-selfies`: `public = false`, `file_size_limit = 5MB`, `allowed_mime_types = [image/jpeg, image/png]`.

### Edge Functions
- `profile-photos`: `ACTIVE`, `verify_jwt: true`
- `delete-account`: `ACTIVE`, `verify_jwt: true`

### Security Advisor Findings
- 3 `SECURITY DEFINER` functions in `public` (`mark_messages_read`, `record_swipe`, `submit_report`) flagged with `WARN` because they are executable by `authenticated`. This is intentional for RPCs, provided internal `auth.uid()` checks are enforced.

---

## 5. Prioritized Findings

| Severity | Area | Finding | Impact |
|---|---|---|---|
| **High** | Database / RLS | `profiles_select_community` exposes `birth_date` and `gender` (even when `show_gender_on_profile = false`) to any eligible adult user. | Exact DOB and hidden gender can be read via direct PostgREST `SELECT`. |
| **High** | Database / RLS | `profiles_select_community` requires `is_discovery_enabled = true`. | Disabling discovery breaks profile visibility for existing matches in Connections/Chat. |
| **High** | Storage / RLS | `storage_profile_photos_insert_own` allows direct client `INSERT` into `profile-photos`. | A modified client can upload raw images with EXIF/GPS metadata, bypassing the `profile-photos` Edge Function. |
| **Medium** | Flutter / Likes | `LikesController` is hardcoded with demo profiles (`Lucía`, `Martina`, `Julieta`). | "Likes" tab does not reflect real backend swipes/likes. |
| **Medium** | Environment | No separate staging vs. production Supabase project. | Risk of mixing test data with production if launched on the same project. |
| **Low** | Flutter / Lint | `flutter analyze` reports 1 warning (`unused_element_parameter` in `onboarding_page.dart:1847`). | Causes `flutter analyze` to exit with code 1 in strict CI. |

---

## 6. Verification & Testing Status

- `flutter analyze`: **Failed (exit code 1)** — 1 warning in `lib/features/onboarding/presentation/onboarding_page.dart:1847:11`.
- `flutter test`: **Blocked by environment** — `WebSocketException: Connection to 'http://127.0.0.1:...#' was not upgraded to websocket, HTTP status code: 403` in this sandboxed shell.
- **Physical Device (`SM A146M`):** Connected and detected via `flutter devices`, ready for `flutter run --dart-define-from-file=.env.local.json` once you approve next steps.
- **Test Accounts:** Not yet created (awaiting your approval to create isolated test users in `vvdlyaczgthxrpjdywax`).

---

## 7. Recommended Next Steps (Awaiting Approval)

1. **Confirm Environment Strategy:** Confirm using `vvdlyaczgthxrpjdywax` as **staging** (currently 0 rows) and creating a separate production project later.
2. **Approve Security Fixes:**
   - Expose a `public_profiles` view or RPC that omits `birth_date` (returning computed `age`) and respects `show_gender_on_profile`, and allows existing matches to view each other even when `is_discovery_enabled = false`.
   - Remove direct `INSERT` on `storage.objects` for `profile-photos` so uploads must go through the `profile-photos` Edge Function.
3. **Create 2 Isolated Test Accounts** in `vvdlyaczgthxrpjdywax` and install the development build on your connected `SM A146M` device to run end-to-end verification.

---

## 8. GPS Location, Geolocation & Discovery Integrity (Section 12)

### Current Implementation Status
- **Flutter Client (`DeviceLocationService`):** **Partially implemented.**
  - [device_location_service.dart](file:///c:/Users/luciano/Downloads/Libertarios-app/lib/features/onboarding/data/device_location_service.dart) uses `geolocator` (`LocationAccuracy.medium`, 12s timeout) and `geocoding` to obtain `latitude`, `longitude`, and a reverse-geocoded `city` name, handling disabled services, temporary denial, and permanent denial.
  - **Gap:** `accuracy` (`position.accuracy`) and `timestamp` (`position.timestamp`) are not captured or stored; there is no background/foreground refresh strategy after onboarding.
- **Database & Backend (`public.profiles`):** **Missing.**
  - `public.profiles` only has `city` (`text`) and `distance_band` (`text`).
  - There are **no** `latitude`, `longitude`, `location_accuracy`, or `location_updated_at` columns in `public.profiles`.
  - Neither `postgis` nor `earthdistance` is installed.
- **Discovery Geographic Filtering & Ranking:** **Missing.**
  - `SupabaseDiscoveryRepository.fetchProfiles` queries `profiles` without any geographic distance calculation, bounding box, or distance-based ranking.
- **Security & Privacy:**
  - Because coordinates are not yet persisted in `profiles`, exact coordinates are not currently exposed in `profiles_select_community`, but when coordinates are added, they **must** be stored in a private table or excluded from `public_profiles` views/RPCs so other users only ever receive coarse `distance_band` / `city`.

### Recommended Next Steps for Geolocation
1. Add a private `profile_locations` table (or private columns excluded from community views) storing `latitude`, `longitude`, `accuracy_meters`, and `updated_at` with strict `auth.uid() = user_id` RLS.
2. Implement a backend RPC (e.g., `fetch_discovery_profiles(p_max_distance_km int)`) using PostGIS (`ST_DWithin` / `ST_Distance`) or Haversine to filter and rank candidates server-side without ever returning raw coordinates to the client.

---

## 9. Proposed SQL Security Corrections (Pending Approval)

### Fix 1 & 2: Protect `birth_date` / hidden `gender` & preserve match visibility when Discovery is off
Create a `SECURITY INVOKER` (or `SECURITY DEFINER` with explicit `auth.uid()` check) view/RPC `public.get_community_profiles(p_ids uuid[] DEFAULT NULL)` that:
- Computes `age` from `birth_date` instead of returning `birth_date`.
- Returns `CASE WHEN show_gender_on_profile THEN gender ELSE NULL END AS gender`.
- Allows viewing a profile if `(is_discovery_enabled = true AND is_onboarding_complete = true)` **OR** the caller has an active match with that user in `public.matches`.
- Once the Flutter client is updated to use this RPC/view, tighten `profiles_select_community` so direct `SELECT` on `public.profiles` is restricted to `auth.uid() = id`.

### Fix 3: Block direct Storage `INSERT` into `profile-photos`
```sql
DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;
```
All uploads must go through the `profile-photos` Edge Function (which validates JWT, 18+ eligibility, file magic bytes, and strips EXIF/GPS metadata before writing with `service_role`).

---

## 10. Test Accounts & Physical Device Status

- **Staging Safety:** Verified `auth.users` had `0` rows in `vvdlyaczgthxrpjdywax` before creating test data.
- **Isolated Test Accounts Created:**
  - `qa.user1@libermatch.test` (`id: 11111111-1111-4111-8111-111111111101`, confirmed, 18+, onboarding complete)
  - `qa.user2@libermatch.test` (`id: 22222222-2222-4222-8222-222222222202`, confirmed, 18+, onboarding complete)
- **Flutter Static Checks:**
  - Fixed `unused_element_parameter` in `lib/features/onboarding/presentation/onboarding_page.dart:1847`.
  - `flutter analyze`: **No issues found!**
  - `dart format --set-exit-if-changed .`: **Formatted 102 files (0 changed).**

---

## 11. Phase 2 Audit: Test Execution, Edge Functions & Remediation Roadmap

### Test Execution Results (`flutter test`)
- **Root Cause of Earlier 403:** The shell environment sets `http_proxy=http://127.0.0.1:58435` and `https_proxy=http://127.0.0.1:58435` without `NO_PROXY=127.0.0.1,localhost`, causing `flutter_tester` WebSocket connections to `127.0.0.1` to fail with HTTP 403.
- **Actual Result with `NO_PROXY=127.0.0.1,localhost`:** **125 passed, 9 failed** (exit code 1):
  - `test/features/authentication/register_page_test.dart`: 4+ failures (UI/validation drift from recent uncommitted edits).
  - `test/features/settings/settings_page_test.dart`: Failed (`Found 0 widgets with text "Datos de acceso"`).
  - `test/features/onboarding/onboarding_page_test.dart`: Failed (`pumpAndSettle timed out` at line 300).
- **CI / Other Checks:**
  - `flutter analyze`: **Passed** (0 issues).
  - `dart format --set-exit-if-changed .`: **Passed** (102 files, 0 changed).
  - Real Supabase E2E & RLS automated tests: **Missing** (0 tests).

### Edge Functions & Realtime
- `supabase_realtime` publication includes `public.messages`.
- `delete-account/index.ts`: Verifies JWT via `admin.auth.getUser(token)`, removes user objects from `profile-photos` and `verification-selfies`, and deletes the user from `auth.users` (cascading to `public.*`).
- `profile-photos/index.ts`: Validates JWT, 18+ eligibility, magic bytes (JPEG/PNG/WebP), and strips EXIF/GPS/XMP metadata before writing with `service_role`.

### Prioritized Remediation Roadmap

| Priority | ID | Issue | Migration Needed? | Risk / Scope |
|---|---|---|---|---|
| **P0** | SEC-01 | `profiles_select_community` exposes `birth_date` and hidden `gender` | Yes | Medium (add `get_community_profiles` RPC/view + update Flutter repos) |
| **P0** | SEC-02 | `storage_profile_photos_insert_own` allows direct `INSERT` bypassing EXIF stripping | Yes | Low (drop direct `INSERT` policy on `storage.objects`) |
| **P1** | SEC-03 | `profiles_select_community` hides existing matches when `is_discovery_enabled = false` | Yes | Low (include `matches` participants in `get_community_profiles`) |
| **P1** | GEO-01 | GPS coordinates from `DeviceLocationService` are not persisted or used in Discovery | Yes | Medium (add private `profile_locations` table + distance RPC) |
| **P1** | QA-01 | 9 failing Flutter widget tests (`register_page_test`, `settings_page_test`, `onboarding_page_test`) | No | Low (align tests/UI after uncommitted edits) |
| **P2** | FUNC-01 | `LikesController` uses hardcoded demo profiles instead of Supabase | No (or RPC) | Medium (wire incoming likes & privacy rules) |
| **P2** | ENV-01 | No separate production vs. staging Supabase project | No | Low (create dedicated production project before beta) |

### Beta-Blocking Risks
1. `P0` RLS/Storage gaps (`birth_date` exposure, direct Storage upload bypassing EXIF stripping).
2. `P1` 9 failing widget tests and 0 automated RLS/E2E tests.
3. `P1` Missing backend GPS persistence and distance-based Discovery.
4. `P2` Hardcoded demo data in `LikesController`.

---

## 12. Physical Android & Live Backend Verification

### Device & Launch
- **Device:** Samsung SM A146M (`R5CW42RVF4M`, Android 15)
- **Package ID:** `com.example.libermatch` (placeholder ID — should be changed before Play Store release)
- **Launch & Render:** `PASS` — App launched via `adb shell monkey -p com.example.libermatch` and rendered without crash (`device_welcome.png` captured).

### Live Backend RLS Verification (`vvdlyaczgthxrpjdywax`)
- **TC-RLS-01 (`anon` access to `public.profiles`):** `PASS` — `SET LOCAL ROLE anon; SELECT count(*) FROM public.profiles;` returned `0`.
- **TC-RLS-02 (`authenticated` User 1 reading User 2's `birth_date` & `gender`):** `FAIL (Confirmed SEC-01)` — `SELECT id, display_name, birth_date, gender FROM public.profiles WHERE id = '22222222-...'` returned `"birth_date":"1994-08-20"` and `"gender":"woman"`.
- **Interactive UI Flows (Login, Onboarding, GPS, Discovery, Chat, Photos):** `NOT TESTED` — App is installed and ready on `SM A146M` for manual interactive walkthrough with `qa.user1@libermatch.test` / `qa.user2@libermatch.test`.

---

## 13. Audit Phase 2 — Test Recovery, Security Remediation & GPS Architecture

### A. Nine Failing Flutter Tests (Root Causes)
All 9 failures in `flutter test` (125 passed, 9 failed) stem from **uncommitted UI/flow refactors** already present in the working tree before this audit:
1. **`test/features/settings/settings_page_test.dart` (1 failure):**
   - `SettingsPage renders sections and toggles discovery visibility` (line 20): Expected `"Datos de acceso"`, actual 0 widgets found. **Root cause:** Outdated test expectation after uncommitted edits to `settings_page.dart`.
2. **`test/features/authentication/register_page_test.dart` (7 failures):**
   - `submits trimmed email and password when valid and terms checked` (line 153): `onSubmit` not invoked (`Actual: <null>`).
   - `shows editorial progress and advances with the form` (line 163) & `keeps progress sequential when terms are checked first` (line 205): Expected `"01 — CUENTA"`, actual 0 widgets.
   - `keeps a valid eight-character password and shows guidance`: Failed due to updated password meter/guidance UI.
   - `shows a loading state and ignores repeated submissions` (line 283): Expected `"Creando cuenta…"`, actual 0 widgets.
   - `shows an inline error when registration is not connected` (line 342): Expected `Key('register_error')`, actual 0 widgets.
   - **Root cause:** Outdated test expectations/selectors after uncommitted edits to `register_page.dart` and `password_strength_meter.dart`.
3. **`test/features/onboarding/onboarding_page_test.dart` (1 failure):**
   - `completes full 11-step onboarding wizard and navigates home` (line 300): `pumpAndSettle timed out`.
   - **Root cause:** Uncommitted `DeviceLocationService` / `onboarding_page.dart` changes introduced an ongoing animation or async location step that prevents `pumpAndSettle()` from settling.

### B. Proposed SQL Migration (`SEC-01`, `SEC-02`, `SEC-03`) — Awaiting Approval
```sql
-- SEC-01 & SEC-03: Safe community profile RPC (no birth_date, respects show_gender_on_profile,
-- and preserves visibility for existing matches even when is_discovery_enabled = false).
CREATE OR REPLACE FUNCTION public.get_community_profiles(p_ids uuid[] DEFAULT NULL)
RETURNS TABLE (
  id uuid,
  display_name text,
  age int,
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
    date_part('year', age((now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date, p.birth_date))::int AS age,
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
      (p.is_onboarding_complete = true AND p.is_discovery_enabled = true AND is_at_least_18(p.birth_date))
      OR EXISTS (
        SELECT 1 FROM public.matches m
        WHERE (m.user_a = auth.uid() AND m.user_b = p.id)
           OR (m.user_b = auth.uid() AND m.user_a = p.id)
      )
    );
$$;

REVOKE ALL ON FUNCTION public.get_community_profiles(uuid[]) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_community_profiles(uuid[]) TO authenticated;

-- Restrict direct SELECT on public.profiles to owner only (after Flutter client switches to RPC).
DROP POLICY IF EXISTS "profiles_select_community" ON public.profiles;

-- SEC-02: Block direct Storage INSERT into profile-photos (force EXIF-stripping Edge Function).
DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;
```
- **Rollback:** Re-create `profiles_select_community` and `storage_profile_photos_insert_own` from `0002_rls_policies.sql` / `0003_storage_and_rpcs.sql` and `DROP FUNCTION public.get_community_profiles(uuid[]);`.

### C. GPS Integration Architecture Proposal — Awaiting Approval
- **Private Table:** `public.profile_locations (user_id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE, latitude double precision NOT NULL, longitude double precision NOT NULL, accuracy_meters double precision, updated_at timestamptz NOT NULL DEFAULT now())`.
- **RLS:** `SELECT`, `INSERT`, `UPDATE`, `DELETE` restricted strictly to `auth.uid() = user_id`. No other user can ever read raw coordinates.
- **Distance Calculation:** Server-side Haversine or PostGIS `ST_DWithin` inside `get_community_profiles`, returning only coarse `distance_band` (never raw `latitude`/`longitude`).
- **Freshness & Consent:** Refresh on foreground app open / Discovery open when `updated_at` is older than 15 minutes; delete automatically via `ON DELETE CASCADE` on account deletion.

### D. Physical Android Manual Test Plan (`SM A146M`, `R5CW42RVF4M`)
1. **Login & Session Persistence:** Log in with `qa.user1@libermatch.test` -> force-close app -> reopen -> verify session persists.
2. **Discovery & Mutual Match:** In Discovery, like `QA Tester 2` -> log in as `qa.user2@libermatch.test` -> like `QA Tester 1` -> verify Match dialog & Connections tab.
3. **Chat & Realtime:** Send message from User 1 -> verify User 2 receives it in Realtime -> restart app -> verify persistence.
4. **GPS Permission:** Trigger location detection -> test Allow, Deny, and Revoke in Android Settings.
5. **Photos:** Upload photo -> verify display -> delete photo.

---

## Phase 1 — Project Integrity & Git Audit

### 1. Executive Summary
Repository integrity on `audit/full-system-audit` (`bbc1f06`) is clean and reproducible. No secrets or `service_role` keys are committed. All 9 failing Flutter tests are preserved as known findings for Phase 2. Phase 2 can safely begin.

### 2. Git State & Baseline Verification
- **Branch:** `audit/full-system-audit`
- **HEAD Commit:** `bbc1f06` (`chore(audit): checkpoint before remediation`)
- **Working Tree:** Clean (`git status --short` empty).
- **Stash:** `stash@{0}: On docs/mi-espacio-ia: WIP on docs/mi-espacio-ia` preserved untouched.
- **Base:** Branched cleanly from `main` (`7bea20c`).

### 3. Repository Structure & Dependencies
- **Structure:** Clean feature-first layout under `lib/` (`app/`, `core/`, `features/`, `shared/`), `test/` (24 test files), `integration_test/` (1 test file), `maestro/`, `supabase/` (6 migrations + 2 Edge Functions), `docs/`, `.github/workflows/flutter-ci.yml`.
- **Dependencies (`pubspec.yaml` / `pubspec.lock`):** Dart SDK `^3.12.0`, 10 direct dependencies (`flutter_riverpod`, `go_router`, `supabase_flutter`, `google_sign_in`, `geolocator`, `geocoding`, `image_picker`, `flutter_slidable`, `smooth_page_indicator`), no dependency overrides.
- **Finding `INT-01` (Low):** `lib/login_preview.dart` exists at `lib/` root as a standalone preview entry point; verify whether it should remain or move to `test/`/`example/`. Does not block Phase 2.

### 4. Environment & Configuration
- `.gitignore` excludes `.env`, `.env.*` (except `.env.example`), `*.jks`, `*.keystore`, `*.p12`, `android/key.properties`.
- `.env.local.json` is excluded from Git and contains only `APP_ENV`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `GOOGLE_WEB_CLIENT_ID` (no `service_role` key).
- **Finding `PKG-01` (Low):** Android `applicationId` is `com.example.libermatch` (placeholder). Must be updated before Play Store release. Does not block Phase 2.

### 5. Supabase Local Structure
- 6 sequential migrations (`0001_initial_schema.sql` through `0006_onboarding_profile_fields.sql`) + 2 Edge Functions (`profile-photos`, `delete-account`).
- **Finding `SUP-01` (Informational):** `supabase/README.md` states migrations/functions have no evidence of being applied, whereas remote `vvdlyaczgthxrpjdywax` has them applied. Documentation is slightly behind actual staging state.

### 6. Testing Infrastructure Inventory
- **Unit & Widget Tests:** 24 files in `test/` (125 passing, 9 failing with `NO_PROXY=127.0.0.1,localhost`).
- **Integration Tests:** 1 file in `integration_test/`.
- **CI:** `.github/workflows/flutter-ci.yml` runs `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`.
- **Gaps:** 0 automated RLS tests, 0 live Supabase E2E tests.

---

## 14. Phase 2 Completion — Registration Test Recovery (`fix(auth): restore registration test coverage`)

### Root Causes of the 7 `register_page_test.dart` Failures
1. **Obsolete `AuthStepProgress` expectations (3 tests):** `AuthStepProgress` (`"01 — CUENTA"`, `"02 — SEGURIDAD"`, `"03 — TÉRMINOS"`, `"TODO LISTO"`, `"0/3"`) was intentionally removed from `register_page.dart` in an earlier UI refactor. Removed the 3 obsolete tests.
2. **Outdated password fixtures (4 submission tests):** `_validatePassword` in `register_page.dart:149-164` enforces at least 8 characters, 1 uppercase letter (`[A-Z]`), and 1 digit (`[0-9]`). The tests used `'secreto123'` (no uppercase) and `'abcdefgh'` (no uppercase, no digit), causing `form.validate()` to return `false` and `_submit()` to exit early. Updated test fixtures to `'Secreto123'` and `'Abcdef12'`.

### Final Phase 2 Verification Results
- `flutter analyze`: **No issues found!** (exit code 0)
- `dart format --set-exit-if-changed .`: **Formatted 102 files (0 changed).** (exit code 0)
- `flutter test` (with `NO_PROXY=127.0.0.1,localhost`): **131/131 All tests passed!** (exit code 0)

---

## 15. 12-Phase Master Audit & Remediation Tracker

| Phase | Name | Status | Commit / Evidence |
|---|---|---|---|
| 1 | Project integrity and Git | `COMPLETED AND VERIFIED` | `bbc1f06` |
| 2 | Test recovery | `COMPLETED AND VERIFIED` | `df4f895`, `52f209b` (`131/131` passing) |
| 3 | Flutter code quality and architecture | `COMPLETED AND VERIFIED` | `docs/audits/PHASE_3_ARCHITECTURE_AUDIT.md` |
| 4 | Authentication and session lifecycle | `VERIFYING` (automated done; device pending) | `fbe47a3` |
| 5 | Supabase security and RLS | `READY FOR FINAL REVIEW` (with accepted Free-plan limitation) | `0007` + `0008` applied; 15/15 SQL/RLS + 4/4 `SECURITY DEFINER` + HTTP photo/EXIF/access + 900s URL expiry `PASS`; `auth_leaked_password_protection` `ACCEPTED PLAN LIMITATION — DEFERRED` |
| 6 | Backend and data model | `COMPLETED AND VERIFIED` | `0009` applied on staging; `SupabaseDiscoveryRepository` updated; `131/131` tests passing (awaiting commit) |
| 7 | Onboarding and profiles | `AUDITING` | `docs/audits/PHASE_7_ONBOARDING_PROFILES_AUDIT.md` (read-only audit complete; awaiting approval) |
| 8 | Geolocation and Discovery | `VERIFYING` (automated & staging SQL done; device GPS pending) | `0010` + `0011` applied on staging; `131/131` tests passing |
| 9 | Likes, matches and connections | `COMPLETED AND VERIFIED` | `0012` applied on staging; 3 real demo accounts created; `LikesController` wired to `get_incoming_likes`; `131/131` tests passing |
| 10 | Messaging and realtime | `VERIFYING` (MSG-01 & MSG-02 fixed; live device Realtime pending) | `131/131` tests passing |
| 11 | Privacy, security and complete UX | `VERIFYING` (`PRIV-01` fixed; `PRIV-02` proposal ready) | `d476aea`, `docs/audits/PHASE_11_PRIVACY_SECURITY_UX_AUDIT.md` |
| 12 | Final audit and beta readiness | `COMPLETED AND VERIFIED` | `docs/audits/PHASE_12_FINAL_SYSTEM_AUDIT.md` — **READY FOR INTERNAL TESTING ONLY** |

### Phase 11.1 — Messaging Reliability & Photo Moderation Planning
- **`PRIV-01`:** Fixed in `lib/features/connections/data/supabase_connections_repository.dart` (`fetchMatches()` fetches up to 50 latest messages per `matchId`) with regression test in `test/features/connections/priv01_per_conversation_messages_test.dart`.
- **`PRIV-02`:** Minimum viable photo moderation proposal documented in `docs/audits/PHASE_11_1_PHOTO_MODERATION_PROPOSAL.md`.

### Phase 12.1 — Physical Device E2E Verification
- **Status:** `BLOCKED` (awaiting authorized QA credentials and second independent session for 2-user Realtime).
- **Evidence:** `docs/audits/PHASE_12_1_PHYSICAL_DEVICE_E2E.md` (`SM_A146M` / `R5CW42RVF4M` connected, Android `15`, `package:com.example.libermatch` installed; `0 PASS`, `0 FAIL`, `18 BLOCKED`). `BETA-01` remains **OPEN**.

### Phase 12.1.1 — QA Testing Environment Preparation
- **Status:** `COMPLETED AND VERIFIED` (environment & QA accounts verified; `BETA-01` remains **OPEN** until interactive execution).
- **Evidence:** `docs/audits/PHASE_12_1_1_QA_ENVIRONMENT_PREPARATION.md`.
