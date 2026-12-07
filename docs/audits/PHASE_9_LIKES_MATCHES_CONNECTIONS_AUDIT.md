# LiberMatch — Phase 9: Likes, Matches & Connections Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `0cd3915`  
**Status:** `AUDITING` (read-only audit complete; awaiting approval for remediation)

---

## 1. Executive Summary
- **Matches & Swipes Backend (`record_swipe`, `matches`, `swipes`):** Strong foundation — `record_swipe` is atomic, server-authoritative, checks `auth.uid()`, `is_eligible_adult_user`, self-swipe, and `is_blocked_between`, normalizes `(least, greatest)`, and uses `ON CONFLICT (user_a, user_b) DO NOTHING` to prevent duplicate matches.
- **Confirmed Gaps:**
  1. **`FUNC-01` (High):** `LikesController` (`lib/features/likes/presentation/state/likes_controller.dart`) returns hardcoded demo profiles (`Lucía`, `Martina`, `Julieta`) even when Supabase is configured; no `get_incoming_likes` RPC exists.
  2. **`SWIPE-01` (Medium):** `record_swipe(p_target_id, p_decision)` does not verify target eligibility (`is_eligible_adult_user(p_target_id)`) or `auth.users` status (`email_confirmed_at`, `deleted_at`, `banned_until`).

---

## 2. Test Results
- `flutter test test/features/connections/` (`NO_PROXY=127.0.0.1,localhost`): Executed (see final report).
- Live `record_swipe` & `LikesController` E2E: `NOT VERIFIED` (pending `get_incoming_likes` RPC).

---

## 3. Phase 9 Remediation & Staging Demo Accounts (`0012`)
- **Product Decision:** "Hardcoded demo profiles are replaced by three real Supabase Staging QA accounts. These accounts are the official demo data for application testing."
- **3 Real Demo Accounts Created in Staging (`vvdlyaczgthxrpjdywax`):**
  - `demo.woman01@libermatch.test` (`33333333-3333-4333-8333-333333333301`, Palermo)
  - `demo.man01@libermatch.test` (`44444444-4444-4444-8444-444444444401`, Recoleta)
  - `demo.woman02@libermatch.test` (`55555555-5555-4555-8555-555555555502`, Belgrano)
- **Migration `0012_phase_9_likes_matches_hardening.sql`:** Applied to staging (`{"success":true}`), hardening `record_swipe` (target eligibility + `auth.users` checks) and adding `get_incoming_likes(p_limit, p_after_id)`.
- **`LikesController`:** Wired to `get_incoming_likes` RPC when `hasSupabaseConfig` is true (never showing hardcoded `Lucía`, `Martina`, `Julieta` in Supabase mode).
- **Verification:** `w1_reciprocal_match_created: true` (`PASS`), `dart format` (`102 files, 0 changed`), `flutter analyze` (`0 issues`), `flutter test` (`131/131` passing).
