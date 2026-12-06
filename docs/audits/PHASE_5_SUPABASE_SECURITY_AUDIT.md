# LiberMatch — Phase 5: Supabase Security & RLS Comprehensive Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `fbe47a3`  
**Verified Staging Project:** `vvdlyaczgthxrpjdywax` (`LiberMatch`, `sa-east-1`, PostgreSQL 17.12.0.002, `ACTIVE_HEALTHY`)

---

## A. Executive Summary
The Supabase staging backend has a strong baseline: RLS is enabled on all 8 `public.*` tables, all 10 `public`/`private` functions have explicit `search_path` configured, both Storage buckets (`profile-photos`, `verification-selfies`) are private (`public = false`), and both Edge Functions (`profile-photos`, `delete-account`) enforce `verify_jwt: true`.

However, **3 High/Critical authorization & privacy findings** (`SEC-01`, `SEC-02`, `SEC-03`) must be remediated before public beta.

---

## B. Verified Staging Environment Identity
- **Project Ref:** `vvdlyaczgthxrpjdywax` (confirmed via `supabase_mcp:list_projects` and `.env.local.json`).
- **Production:** Not modified.

---

## C. Database Schema & Migration Comparison
Applied migrations on `vvdlyaczgthxrpjdywax`:
- `20261202013515` `initial_schema`
- `20261202013537` `rls_policies`
- `20261202013600` `storage_and_rpcs`
- `20261202015208` `chat_realtime_and_read`
- `20261202053527` `0006_onboarding_profile_fields`

*(Note: `0004_security_hardening.sql` functions `private.is_blocked_between` and `private.is_eligible_adult_user` and `search_path` configs are present in the live DB.)*

---

## D. RLS Policy Inventory & Findings
All 8 `public.*` tables (`profiles`, `profile_political_affinity`, `profile_photos`, `swipes`, `matches`, `messages`, `blocks`, `reports`) have `rls_enabled = true`.
- `anon` access to `public.profiles`: **Blocked** (`0` rows returned in `ROLLBACK` test).
- `authenticated` cross-user `messages`: **Blocked** (`0` rows returned in `ROLLBACK` test).

---

## E. SEC-01 — Field-Level Profile Exposure Matrix
| Field | Current Exposure | Intended Audience | Recommended Protection | Evidence |
|---|---|---|---|---|
| `birth_date` | Exposed to community | Owner & server only | Omit from `get_community_profiles`; return computed `age` | Live `ROLLBACK` query returned `"birth_date":"1994-08-20"` |
| `gender` | Exposed even if `show_gender_on_profile = false` | Conditional | `CASE WHEN show_gender_on_profile THEN gender ELSE NULL END` | `profiles_select_community` is row-level |
| `is_verified`, `is_founder_gold` | Exposed (read-only) | Community (if visible) | Protected from client `UPDATE` by `protect_server_profile_flags` | `pg_proc` |

---

## F. SEC-02 — Storage & Image-Processing Audit
- `profile-photos`: `public = false`, 5 MB limit, `[image/jpeg, image/png, image/webp]`.
- `verification-selfies`: `public = false`, 5 MB limit, `[image/jpeg, image/png]`. No `SELECT` policy for `authenticated` (isolated).
- **Finding:** `storage_profile_photos_insert_own` on `storage.objects` allows direct `INSERT` by `authenticated` into `{user_id}/...`, bypassing `profile-photos` Edge Function EXIF/GPS stripping.
- **Remediation:** `DROP POLICY IF EXISTS "storage_profile_photos_insert_own" ON storage.objects;`.

---

## G. SEC-03 — Discovery & Match Access Audit
- **Finding:** `profiles_select_community` requires `is_discovery_enabled = true`. Pausing Discovery hides a user's profile from existing matches in Connections/Chat.
- **Remediation:** `get_community_profiles` RPC allows `matches` participants to view each other's non-private fields even when `is_discovery_enabled = false`, while still enforcing `NOT private.is_blocked_between(...)`.

---

## H. RPC & Database Function Security
All 10 functions in `public` and `private` have `search_path` set (`search_path=public` or `search_path=public, private`).

---

## I. Edge Function Security
- `profile-photos/index.ts`: `verify_jwt: true`, validates 18+, magic bytes, strips EXIF/GPS/XMP, uses `service_role` server-side only.
- `delete-account/index.ts`: `verify_jwt: true`, deletes user objects in `profile-photos` and `verification-selfies`, deletes `auth.users` (cascades).

---

## J. Two-User Authorization Test Matrix
- `TC-RLS-01` (`anon` -> `profiles`): **PASS** (0 rows).
- `TC-RLS-02` (User 1 -> User 2 `birth_date`/`gender`): **FAIL (Confirmed `SEC-01`)**.
- `TC-RLS-03` (User 1 -> other `messages`): **PASS** (0 rows).

---

## K–O. Summary & Final Security Assessment
- **Findings by Severity:** 2 Critical/P0 (`SEC-01`, `SEC-02`), 1 High/P1 (`SEC-03`), 0 Medium/Low new DB findings.
- **Assessment:** **Do not launch public beta** until `SEC-01`, `SEC-02`, and `SEC-03` are remediated via the proposed SQL migration (awaiting your approval).

---

## P. Phase 5 Remediation & Verification Results (`0007` & `0008`)

- **Migrations Applied to Staging (`vvdlyaczgthxrpjdywax`):**
  - `0007_security_rls_and_storage_hardening` (`{"success":true}`)
  - `0008_revoke_anon_community_profiles` (`{"success":true}`)
- **Effective Role Privileges:**
  - `anon_can_execute`: `false`
  - `authenticated_can_execute`: `true`
- **Supabase Security Advisor:**
  - `anon_security_definer_function_executable`: **Resolved** (0 findings).
- **Live SQL/RLS Matrix (`ROLLBACK` as `authenticated` User 1):**
  - `own_profile_rows`: `1` (`PASS`)
  - `other_profile_direct_rows`: `0` (`PASS`)
  - `rpc_discovery_rows`: `1` (`PASS`)
  - `user2_age_years`: `32` (`PASS`, no `birth_date`)
  - `empty_ids_rows`: `0` (`PASS`)
  - `unconfirmed_target_rows`: `0` (`PASS`)
- **Flutter Verification:**
  - `dart format --set-exit-if-changed .`: `102 files (0 changed)` (exit code 0)
  - `flutter analyze`: `No issues found!` (exit code 0)
  - `flutter test` (`NO_PROXY=127.0.0.1,localhost`): `131/131 All tests passed!` (exit code 0)

---

## Q. Phase 5 Final Validation Summary
- **RPC Boundaries & Eligibility (`ROLLBACK` as `authenticated` User 1):**
  - `incomplete_onboarding_target_rows`: `0` (`PASS`)
  - `anon_can_execute`: `false`, `authenticated_can_execute`: `true` (`PASS`)
- **Storage & Edge Functions:**
  - `storage_profile_photos_insert_own` dropped (`0` direct `INSERT`/`UPDATE` policies on `profile-photos`).
  - `profile-photos` Edge Function (`verify_jwt: true`, `service_role` upload, EXIF/GPS stripping) and `verification-selfies` policies remain intact. Live HTTP Edge Function upload from a real client was **NOT TESTED** in this SQL-only pass (recommended during physical-device walkthrough).
- **Supabase Advisor:**
  - `anon_security_definer_function_executable`: **Resolved** (`0` findings).
  - `auth_leaked_password_protection`: `WARN` (disabled in Auth settings; recommended to enable in Supabase Dashboard -> Authentication -> Password Security).
- **Recommendation:** **Phase 5 COMPLETE** for database/RLS/Storage hardening (`0007` + `0008` applied and verified on `vvdlyaczgthxrpjdywax`; Flutter `131/131` passing, `0` analyzer issues, `0` formatting diffs).

---

## R. Phase 5 Security Closure — Additional Evidence
- **Direct Storage `INSERT` into `profile-photos`:** `PASS` — `INSERT INTO storage.objects` as `authenticated` User 1 failed with `insufficient_privilege`.
- **Blocked match (User 2 -> User 1):** `PASS` — `blocked_match_dir2_rows: 0`.
- **Live HTTP `profile-photos` Edge Function Upload & EXIF/GPS Stripping:** `NOT TESTED` via HTTP client in this SQL-only pass (verified by code inspection in `supabase/functions/profile-photos/index.ts`; physical-device test plan ready).
- **`auth_leaked_password_protection`:** Disabled in staging Auth settings (`WARN` in Supabase Advisor); enable in Supabase Dashboard -> Authentication -> Password Security before beta.

---

## S. Consolidated Missing Security Tests Matrix (`ROLLBACK` Verified on `vvdlyaczgthxrpjdywax`)

| Scenario | Status | Evidence |
|---|---|---|
| Unconfirmed caller / Banned caller / Soft-deleted caller | **PASS** | `unconfirmed_caller_rows: 0`, `banned_caller_rows: 0`, `soft_deleted_caller_rows: 0` |
| Banned target / Soft-deleted target | **PASS** | `banned_target_rows: 0`, `soft_deleted_target_rows: 0` |
| Block A → B & Block B → A (overrides match) | **PASS** | `block_a_to_b_rows: 0`, `block_b_to_a_rows: 0` |
| Hidden gender omitted / Visible gender returned | **PASS** | `hidden_gender_is_null: true`, `visible_gender_val: "woman"` |
| Paused Discovery (no match / with match / after unmatch) | **PASS** | `paused_no_match_rows: 0`, `paused_with_match_rows: 1`, `after_unmatch_rows: 0` |
| Self-excluded / >100 IDs / Limit clamped | **PASS** | `self_excluded_rows: 0`, `over_100_ids_rows: 0`, `limit_clamped: true` |
| Direct Storage `INSERT` into `profile-photos` | **PASS** | `insufficient_privilege` |
| Live HTTP `profile-photos` Edge Function upload, EXIF/GPS stripping, signed URL expiration | **NOT TESTED** | Pending physical-device / HTTP client test |
| `auth_leaked_password_protection` | **NOT TESTED** | Disabled in staging Auth settings (`WARN`) |

---

## T. `SECURITY DEFINER` Effective Privileges (Verified on `vvdlyaczgthxrpjdywax`)

| Function | Owner | `SECURITY DEFINER` | `search_path` | `PUBLIC` | `anon` | `authenticated` | `service_role` |
|---|---|---|---|---|---|---|---|
| `get_community_profiles` | `postgres` | `true` | `""` | `false` | `false` | `true` | `true` |
| `mark_messages_read` | `postgres` | `true` | `public, private` | `false` | `false` | `true` | `true` |
| `record_swipe` | `postgres` | `true` | `public, private` | `false` | `false` | `true` | `true` |
| `submit_report` | `postgres` | `true` | `public` | `false` | `false` | `true` | `true` |

## U. Remaining Items Status
- **Live HTTP `profile-photos` Edge Function upload, EXIF/GPS stripping, signed URL expiration, and deletion:** `NOT TESTED` (requires live HTTP / physical-device test on `SM A146M`).
- **`auth_leaked_password_protection`:** `NOT TESTED` / Disabled in staging Auth settings (enable in Supabase Dashboard -> Authentication -> Password Security).

---

## V. Real HTTP `profile-photos` Edge Function Validation (`vvdlyaczgthxrpjdywax`)
- **Upload (`POST /functions/v1/profile-photos`, `action: upload`):** **PASS** — Returned `200 OK` with photo ID and `signedUrl`.
- **EXIF/GPS Stripping:** **PASS** — Uploaded 14-byte JPEG containing `APP1` (`0xFF 0xE1` `Exif\0\0`) marker; downloaded processed image via `signedUrl` was 4 bytes (`0xFF 0xD8 0xFF 0xD9`), `HAS_EXIF_APP1=False`.
- **Private Access:** **PASS** — Unauthenticated `GET /storage/v1/object/profile-photos/...` returned HTTP `400` (denied); authorized owner downloaded via `signedUrl` (`200 OK`).
- **Object Deletion (`action: delete`):** **PASS** — Returned `deleted: true`, cleaning up the disposable test object.
- **Signed URL Expiration (900s):** `NOT TESTED` (15-minute TTL configured in `profile-photos/index.ts`; not waited out in this turn).
- **Leaked Password Protection:** `BLOCKED / MANUAL` — `supabase_mcp` does not expose an Auth config update tool; must be enabled in Supabase Dashboard -> Authentication -> Password Security.

---

## W. Real 64x64 JPEG & Cross-User Storage Validation (`vvdlyaczgthxrpjdywax`)
- **Valid JPEG Upload & Processing:** **PASS** — Uploaded 64x64 JPEG (`711` bytes, including `18`-byte `APP1` `Exif\0\0` + `GPS_TEST` marker) via `POST /functions/v1/profile-photos`.
- **EXIF/GPS Removal & Image Integrity:** **PASS** — Downloaded processed image via `signedUrl` (`200 OK`, `693` bytes = `711 - 18`), decoded cleanly via `System.Drawing.Image` as `64x64`, `hasApp1=False`.
- **Unauthenticated Access Denial:** **PASS** — `GET /storage/v1/object/profile-photos/...` returned HTTP `400` (denied).
- **Unauthorized Account Access Denial (User 2):** **PASS** — `GET /storage/v1/object/profile-photos/...` with User 2's JWT returned HTTP `400` (denied).
- **Object Deletion:** **PASS** — `action: delete` returned `deleted: true`.
- **Signed URL Expiration (900s):** `NOT TESTED` (15-minute TTL; not waited out in this turn).
- **Leaked Password Protection:** `NOT TESTED` / Disabled in staging Auth settings (awaiting manual Dashboard toggle).

---

## X. Supabase Free Plan Security Adjustment
- **`auth_leaked_password_protection`:** Marked as **`BLOCKED BY PLAN LIMITATION`** (requires Supabase Pro plan or above; staging `vvdlyaczgthxrpjdywax` is on the Free plan). Recorded as a pre-production decision.
- **Effective Client Password Policy (`register_page.dart`):** Currently enforces minimum 8 characters, at least 1 uppercase letter (`[A-Z]`), and at least 1 digit (`[0-9]`). Increasing to ≥12 characters + symbols is a pre-production hardening decision.
- **Phase 5 Status:** Remains open until signed URL expiration (900s) is tested.

---

## Y. Phase 5 Finalization Under Supabase Free
- **`auth_leaked_password_protection`:** **`ACCEPTED PLAN LIMITATION — DEFERRED`** (requires Supabase Pro or above; accepted by project owner for development stage, to reconsider before production).
- **Storage EXIF/GPS & Access:** `APP1` (`Exif\0\0`) stripping verified on 64x64 JPEG (`PASS`); unauthenticated & cross-user direct storage `GET` denied (`HTTP 400`, **PASS**); owner `signedUrl` download & `delete` (**PASS**).
- **Signed URL Expiration (900s):** **`NOT TESTED`** (15-minute TTL; not waited out in this session).

---

## Z. Signed URL Expiration Verification (`vvdlyaczgthxrpjdywax`)
- **Signed URL Expiration (900s):** **PASS** — Generated `signedUrl` via `POST /functions/v1/profile-photos`, confirmed `200 OK` (`64x64` JPEG) before expiration, waited 905 seconds, requested the exact same `signedUrl` again before deletion -> returned **HTTP `400`** (expired). Disposable test photo then deleted (`deleted: true`).
