# LiberMatch — Engineering Playbook

Every meaningful feature or bugfix in LiberMatch must follow these 9 stages. For small, unambiguous changes, keep the process proportional, but never skip testing and verification.

## Stage 1 — Understand

- Identify the actual user need.
- Clarify what should happen, who can perform the action, and under which conditions.

## Stage 2 — Inspect

- Read the relevant code and documentation (`docs/PRODUCT.md`, `docs/SECURITY.md`, `docs/USER_FLOWS.md`, `docs/ACCEPTANCE_CRITERIA.md`).
- Identify existing implementations, controllers, repositories, and dependencies.
- Never create a second implementation when an existing one should be extended.

## Stage 3 — Specify

Define explicitly:

- Main user journey.
- Alternate journeys.
- Validation rules.
- Loading states.
- Success states.
- Error states.
- Cancellation behavior.
- Retry behavior.
- Empty states.
- Permission requirements.
- Security implications.

## Stage 4 — Plan

- Create a clear implementation plan listing affected files, dependencies, tests to write, and acceptance criteria.
- Present proposed solutions for approval when product or architectural decisions are involved.

## Stage 5 — Test First

- Write or update unit, widget, integration, or Maestro tests that describe the expected behavior.
- When appropriate, demonstrate that the tests fail before implementation.

## Stage 6 — Implement

- Follow the existing architecture (`lib/app/`, `lib/features/`, `lib/shared/`) and Riverpod/GoRouter conventions.
- Avoid unnecessary abstractions, new dependencies, and unrelated refactoring.

## Stage 7 — Verify

Run all applicable checks:

- `dart format --set-exit-if-changed .`
- `flutter analyze`
- `flutter test` (unit and widget tests)
- `flutter test integration_test/` (when applicable)
- `maestro test maestro/...` (when applicable)

## Stage 8 — Review

Check for:

- Missing navigation states or contradictory routes.
- Missing or unclear error messages.
- Incorrect permissions or missing RLS/backend checks.
- Data persistence problems.
- Duplicate logic.
- Accessibility problems (Semantics, tap targets >= 48x48, text scaling).
- Security regressions.
- Documentation inconsistencies.

## Stage 9 — Report

Provide:

- Actual test results (distinguishing passed, failed, skipped, not configured).
- Modified files.
- Known limitations and remaining work.
- Never claim a test passed if it was not executed.
