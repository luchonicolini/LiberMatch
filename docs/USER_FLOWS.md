# LiberMatch — User Flow Specification

This document defines the expected behavior of LiberMatch user journeys. Proposed functionality or pending product decisions are explicitly labeled.

## 1. Authentication State Model

The application must model authentication and access states explicitly:

- `unauthenticated`: No active Supabase session. User may access Welcome, Demo Preview, Login, Register, and Password Recovery.
- `authenticating`: An authentication request (email/password or OAuth) is in progress. Duplicate submissions must be prevented.
- `emailConfirmationPending`: Account created in Supabase, but no active session was returned because email confirmation is required. User is **not** authenticated.
- `authenticated`: Active, valid Supabase session exists.
- `ageEligibilityPending`: Authenticated user has not yet provided or passed the 18+ age check.
- `profileIncomplete`: Authenticated and 18+ eligible, but onboarding is incomplete.
- `eligibleForOnboarding`: Authenticated, 18+ eligible, ready to start or resume onboarding.
- `eligibleForDiscovery`: Authenticated, 18+ eligible, and onboarding complete.
- `accountRestricted`: Account is suspended, under-18, or blocked from community features.
- `authenticationError`: Authentication failed with an actionable, user-friendly error.

## 2. Email Registration Flow

1. User opens Registration from Welcome or Login.
2. User enters email and password (and any required fields).
3. Client-side validation runs (required fields, valid email format, password requirements).
4. Supabase creates the account.
5. Application checks whether an active session was returned.
6. If email confirmation is required and no session exists, transition to `emailConfirmationPending` and show a dedicated confirmation-pending screen.
7. Explain clearly that the user must check their inbox.
8. Provide resend confirmation functionality when supported by Supabase.
9. Handle invalid or expired confirmation links with clear recovery guidance.
10. Recheck authentication state after confirmation.
11. Continue to `ageEligibilityPending` / `eligibleForOnboarding` once a valid session exists.

> **Rule:** The application must never silently assume that registration means a fully authenticated user.

## 3. Google Authentication Flow

1. User selects **Continue with Google**.
2. Native or supported OAuth flow starts (`authenticating`).
3. User authenticates or cancels.
   - If cancelled, return cleanly to the previous screen without error.
   - If OAuth fails, show an understandable error (`authenticationError`).
4. Application receives and validates the Supabase authentication state.
5. Application retrieves the corresponding profile state from backend.
6. Application determines whether this is a new or existing account:
   - New user → `ageEligibilityPending` / `eligibleForOnboarding`.
   - Existing user with incomplete profile → resume onboarding from the appropriate step.
   - Existing user with complete profile and 18+ eligibility → `eligibleForDiscovery` (`/discovery`).
   - Restricted or ineligible account → `accountRestricted`.

> **Rule:** Login and registration must not produce contradictory navigation. Post-authentication destination must always depend on actual account state.

## 4. Additional Flows

- **Password recovery:** Request reset email, show confirmation message without leaking account existence, handle invalid/expired reset links.
- **Sign out:** Clear local session and state, return to Welcome (`unauthenticated`).
- **Account deletion:** Require explicit confirmation; delete/anonymize backend data; sign out.
- **Onboarding persistence:** Persist progress so incomplete users resume where they left off.
- **Profile editing:** Validate and persist changes; reflect updates in Discovery and Profile preview.
- **Discovery pause and resume:** Toggle discovery visibility; show appropriate empty/paused state.
- **Match creation:** Mutual interest creates a match and notifies both users.
- **Chat access:** Only matched, non-blocked participants can open and send messages.
- **Block and report:** Immediately hide blocked/reported user and persist report server-side.
- **Permission denial:** Explain purpose before requesting permissions (e.g., photos, location); provide graceful fallback if denied.
- **Network failure:** Show clear offline/retry state without losing user input.
