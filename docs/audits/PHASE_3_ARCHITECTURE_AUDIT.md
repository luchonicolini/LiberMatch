# LiberMatch — Phase 3: Flutter Code Quality & Architecture Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `52f209b` (`fix(auth): restore registration test coverage`)  
**Stash Preserved:** `stash@{0}: On docs/mi-espacio-ia: WIP on docs/mi-espacio-ia`

---

## A. Executive Summary
LiberMatch has a clean feature-first directory structure (`lib/app/`, `lib/core/`, `lib/features/`, `lib/shared/`), zero `TODO`/`FIXME`/`print()` statements, and a passing static analysis + unit/widget test suite (**131/131**). However, the codebase exhibits **two oversized UI files** (`onboarding_page.dart` at 1,852 lines; `profile_edit_sheets.dart` at 1,347 lines), **one unused widget file** (`auth_step_progress.dart`), **one hardcoded demo controller** (`LikesController`), and **duplicated option lists** across onboarding and profile editing. The architecture is **maintainable enough to continue development**, provided these targeted issues are addressed incrementally.

---

## B. Findings

### `ARCH-01` (Medium) — Oversized UI files (`onboarding_page.dart` & `profile_edit_sheets.dart`)
- **Affected files:** `lib/features/onboarding/presentation/onboarding_page.dart` (1,852 lines), `lib/features/profile/presentation/widgets/profile_edit_sheets.dart` (1,347 lines).
- **Evidence:** Both files combine step/sheet orchestration, form state, and all sub-step/sheet UI widgets in a single file.
- **Why it matters:** Increases merge conflicts, slows IDE/review cycles, and makes isolated widget testing harder.
- **Recommended remediation:** Extract each onboarding step and edit sheet into dedicated files under `widgets/`. (Maintainability risk, not a runtime bug.)

### `ARCH-02` (Low) — Duplicated habit/option constants between Onboarding and Profile Edit
- **Affected files:** `lib/features/onboarding/presentation/onboarding_page.dart:89` and `lib/features/profile/presentation/widgets/profile_edit_sheets.dart:20`.
- **Evidence:** Both files independently define habit option lists (`'Todos los días'`, etc.).
- **Recommended remediation:** Extract shared profile option constants into `lib/features/profile/domain/` or `lib/shared/`. (Maintainability risk.)

### `DEAD-01` (Low) — Unused `auth_step_progress.dart` widget
- **Affected file:** `lib/features/authentication/presentation/widgets/auth_step_progress.dart`.
- **Evidence:** `AuthStepProgress` was removed from `register_page.dart` and `register_page_test.dart` in Phase 2; no remaining production references.
- **Recommended remediation:** Remove `auth_step_progress.dart` once confirmed it will not be reused. (Dead code.)

### `FUNC-01` (Medium) — `LikesController` uses hardcoded demo data
- **Affected file:** `lib/features/likes/presentation/state/likes_controller.dart`.
- **Evidence:** Returns hardcoded profiles (`Lucía`, `Martina`, `Julieta`) even when Supabase is configured.
- **Recommended remediation:** Wire to Supabase incoming likes query/RPC after `SEC-01`/`SEC-03` are resolved. (Incomplete feature integration.)

### `PKG-01` (Low) — Placeholder Android `applicationId`
- **Affected file:** `android/app/build.gradle.kts` (`com.example.libermatch`).
- **Recommended remediation:** Update to final Play Store application ID before release.

---

## C. Architecture Overview
- **State Management:** Riverpod (`NotifierProvider`, `Provider`) with repository providers returning `null` when `SUPABASE_URL`/`SUPABASE_ANON_KEY` are absent (enabling offline widget tests). `deviceLocationServiceProvider` now follows this same DI pattern.
- **Routing:** Centralized in `lib/app/router/app_router.dart` (`GoRouter` with `AccessState` refresh listenable).
- **Error Handling:** `AppLogger` in `lib/core/logging/app_logger.dart`; `AccessController.hydrateFromBackend()` uses an 8-second timeout and transitions to `AuthStatus.profileFetchError` on failure.

---

## D. Testing Results (Baseline)
- `flutter analyze`: **No issues found!** (exit code 0)
- `dart format --set-exit-if-changed .`: **Formatted 102 files (0 changed).** (exit code 0)
- `flutter test` (`NO_PROXY=127.0.0.1,localhost`): **131/131 All tests passed!** (exit code 0)
- `integration_test/app_test.dart`: Present (1 file), not executed on device in this phase.

---

## E. Deferred Issues (Later Phases)
- `SEC-01`, `SEC-02`, `SEC-03` (Supabase RLS & Storage security migration).
- `GEO-01` (Private `profile_locations` table & server-side distance RPC).
- Live Supabase E2E & physical device interactive walkthrough on `SM A146M`.

---

## F. Final Assessment
**Maintainable.** No blocking architectural bugs were found in the Flutter client. Development can safely proceed to the Supabase security (`SEC-01..03`) and geolocation (`GEO-01`) phases.
