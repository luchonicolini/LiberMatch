# Phase 12.1.1 — QA Testing Environment Preparation

**Date:** 2026-12-07  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `d476aea` (`fix(messaging): fetch latest message per conversation`)  
**Staging Backend:** `vvdlyaczgthxrpjdywax` (`sa-east-1`, `ACTIVE_HEALTHY`)

---

## 1. Git Baseline

- **Branch:** `audit/full-system-audit`
- **HEAD:** `d476aea`
- **Preserved State:** Uncommitted Phase 12 / 12.1 audit docs, untracked `PHASE_3_ARCHITECTURE_AUDIT.md` & `PHASE_7_ONBOARDING_PROFILES_AUDIT.md`, and `stash@{0}` all intact.

---

## 2. Existing QA Authentication Mechanisms

- **Authenticated QA Accounts:** Standard email/password login (`SupabaseAuthRepository.signInWithEmail`) against Supabase Staging (`vvdlyaczgthxrpjdywax`) configured via `--dart-define-from-file=.env.local.json` (excluded from Git).
- **UI Tester Mode / Automated Test Fixtures:** `test/` widget/unit tests use in-memory fake/mock repositories and `buildTestApp()`, which do **not** bypass live Supabase authentication in production/staging builds.
- **No Auth Bypass:** There is no public QA login endpoint, hardcoded password, or `service_role` key in Flutter.

---

## 3. Official QA Account Verification Status (Read-Only Staging)

Verified via read-only SQL on `vvdlyaczgthxrpjdywax`:

| Email | Email Confirmed | Profile Exists | Display Name | Discovery Enabled | Private Location |
|---|---|---|---|---|---|
| `demo.man01@libermatch.test` | `true` | `true` | `true` | `true` | `true` |
| `demo.woman01@libermatch.test` | `true` | `true` | `true` | `true` | `true` |
| `demo.woman02@libermatch.test` | `true` | `true` | `true` | `true` | `true` |

All three official QA accounts are **verified, complete, and eligible for Discovery**.

---

## 4. Safe Credential Provisioning Recommendation

- **Recommended Method:** **Manual interactive login** by the project owner / authorized human tester directly on the login screen of each device/emulator using the Staging QA account emails and their owner-held passwords.
- **Prohibited:** Hardcoding passwords in Dart/tests/scripts, creating a bypass endpoint, or requesting/printing passwords in chat or logs.

---

## 5. Two-Session Testing Recommendation

- **Available Hardware + Emulator:**
  1. **Session 1 (Physical Device):** Samsung Galaxy A14 (`SM_A146M`, ADB ID `R5CW42RVF4M`, Android `15`, connected & authorized).
  2. **Session 2 (Android Emulator):** `Pixel_10` (detected via `flutter emulators`, ready to launch with `flutter emulators --launch Pixel_10`).
- **Isolation:** Each Android instance maintains its own isolated app sandbox and `supabase_flutter` session storage, so signing in as User A on `SM_A146M` and User B on `Pixel_10` will not overwrite each other's auth state.

---

## 6. Build Reproducibility Assessment

- **Flutter SDK:** `Flutter 3.44.9` (`channel stable`, `Dart 3.12.2`).
- **Environment Config:** `.env.local.json` is present and gitignored.
- **Android `applicationId`:** `com.example.libermatch` (placeholder; keep unchanged during QA).
- **Reproducibility:** The app can be cleanly built and run from `d476aea` using `flutter run --dart-define-from-file=.env.local.json -d R5CW42RVF4M` (and `-d <emulator_id>` for `Pixel_10`).

---

## 7. Exact User Actions Required to Resume Phase 12.1

1. Launch the second session if desired: `flutter emulators --launch Pixel_10`.
2. Build/run from `d476aea` on `R5CW42RVF4M` (and `Pixel_10`) with `--dart-define-from-file=.env.local.json`.
3. **Interactively sign in** on `SM_A146M` as QA Account A (e.g., `demo.woman01@libermatch.test`) and on `Pixel_10` as QA Account B (e.g., `demo.man01@libermatch.test`) using the owner-held passwords.
4. Execute Groups `A–E` and record the observed results.

---

## 8. Remaining Blockers

- **`BETA-01` (P1 — High):** Remains **OPEN** until Groups `A–E` are executed and pass on `SM_A146M` + second session.
