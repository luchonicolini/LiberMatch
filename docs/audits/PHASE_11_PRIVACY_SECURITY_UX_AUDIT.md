# LiberMatch — Phase 11: Privacy, Security & Complete UX Audit

**Date:** 2026-12-07  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `c2c391d`  
**Status:** **AUDIT COMPLETED, FINDINGS DOCUMENTED, REMEDIATION NOT STARTED**

---

## 1. Executive Summary
Across Phases 1–10.1, LiberMatch has established strong server-side privacy and authorization controls: `get_community_profiles` / `get_discovery_profiles` / `get_incoming_likes` / `record_swipe` / `mark_messages_read` (`SECURITY DEFINER`, `SET search_path = ''` or explicit `search_path`, `anon` revoked), `private.profile_locations` isolated from PostgREST, private `profile-photos` & `verification-selfies` buckets with EXIF-stripping Edge Function, and `131/131` passing Flutter tests. No **Critical** or **High** unaddressed vulnerabilities remain in the audited code/database.

---

## 2. Personal Data Inventory (Summary)
- **Email (`auth.users.email`):** Private to Auth/owner; never exposed in `public.profiles` or RPCs.
- **Birth Date (`profiles.birth_date`):** Owner-only; never returned by community/discovery/likes RPCs (only computed `age_years`).
- **Gender (`profiles.gender`):** Masked by `show_gender_on_profile` server-side.
- **Political Affinity (`profile_political_affinity`):** Separate table with `consent_granted` & `is_visible` enforced by trigger & RLS.
- **GPS Coordinates (`private.profile_locations`):** `private` schema, PostGIS `geography(Point, 4326)`, `<= 500 m` accuracy, 24h TTL, `ON DELETE CASCADE`; only coarse `distance_band` returned.
- **Discovery Radius (`profiles.discovery_radius_km`):** `1–100` km (default `25`), owner-only, never returned in RPCs.
- **Photos (`profile-photos`, `verification-selfies`):** Private buckets; `profile-photos` uploads forced through Edge Function (EXIF/GPS stripped); `verification-selfies` isolated from community.
- **Messages (`messages`):** Participant-only RLS + `is_blocked_between` check; `ON DELETE CASCADE`.

---

## 3. Findings (Phase 11)
- **`PRIV-01` (Medium — `DESIGN/UX CONCERN`):** Global message limit `(matchIds.length * 50).clamp(50, 1000)` in `SupabaseConnectionsRepository.fetchMatches()` could theoretically starve older/less-active conversations if a user has many very active chats.
- **`PRIV-02` (Low — `DESIGN/UX CONCERN`):** `profile-photos` moderation pipeline (`pending_review` -> `approved`) has no automated/human moderation UI in this repo (`supabase/README.md`).
- **`PRIV-03` (Informational — `ACCEPTED LIMITATION`):** `auth_leaked_password_protection` deferred (Supabase Free plan); self-declared `birth_date` is not independent ID verification; GPS spoofing cannot be 100% prevented on client devices.
- **`PRIV-04` (Informational — `NOT TESTED`):** Physical-device (`SM A146M`) walkthrough for Auth/session switching (Phase 4), GPS permissions/revocation (Phase 8), Likes/Matches E2E (Phase 9), and live 2-user Realtime chat (Phase 10).
- **Premium & Women Founders:** `is_founder_gold` is protected server-side by `protect_server_profile_flags` trigger; in-app purchases/subscriptions are not yet implemented (product proposal).
- **Ley 25.326 (Argentina):** Consent, purpose, minimization, and `delete-account` cascade align with core principles; formal legal counsel review required before public launch.

## Phase 11.1 Resolution Summary
- **`PRIV-01` (Medium) — Resolved:** `SupabaseConnectionsRepository.fetchMatches()` now queries the latest 50 messages per `matchId` instead of a single global `inFilter` limit, with regression test coverage in `test/features/connections/priv01_per_conversation_messages_test.dart`.
- **`PRIV-02` (Low) — Designed:** Minimum viable photo moderation proposal documented in `docs/audits/PHASE_11_1_PHOTO_MODERATION_PROPOSAL.md` (design-only; no runtime/DB changes in Phase 11.1).
