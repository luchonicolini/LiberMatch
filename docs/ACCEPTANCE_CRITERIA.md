# LiberMatch — Acceptance Criteria

Every feature must have objective acceptance criteria before implementation is considered complete.

---

### Email Registration

**User story**

As a new user, I want to register with my email and password so that I can create a LiberMatch account and verify my email before accessing the community.

**Preconditions**

- User is in `unauthenticated` state.

**Expected behavior**

- Registration screen validates email format and password requirements before submission.
- Submitting valid credentials shows a loading state and prevents duplicate submissions.
- When Supabase requires email confirmation (no session returned), the app navigates to a dedicated confirmation-pending screen explaining to check the inbox.
- Resend confirmation email is available when supported.

**Alternative scenarios**

- Invalid email or weak password shows inline validation errors.
- User cancels or navigates back to Welcome/Login without crashing.

**Error scenarios**

- Network failure or Supabase error displays a clear, retryable error message.
- Already-registered email shows appropriate guidance.

**Security requirements**

- User with no active session is never treated as authenticated or allowed into `/discovery` or `/onboarding`.

**Tests**

- `test/features/authentication/register_page_test.dart`
- `maestro/authentication/email_registration.yaml`

**Acceptance criteria**

- [ ] Required fields and email/password formats are validated.
- [ ] Loading state disables duplicate submissions.
- [ ] Confirmation-pending screen is shown when no session is returned.
- [ ] Unconfirmed user cannot access authenticated routes.

---

### Email Login

**User story**

As a returning user, I want to sign in with my email and password so that I can access my account at the exact stage where I left off.

**Preconditions**

- User is in `unauthenticated` state.

**Expected behavior**

- Valid credentials authenticate the user and route based on actual account state (age gate, onboarding, or Discovery).
- Loading state prevents duplicate submissions.

**Alternative scenarios**

- Unconfirmed account receives clear guidance to confirm email (and resend if supported).

**Error scenarios**

- Invalid credentials or network errors show understandable, non-technical error messages.

**Security requirements**

- No hardcoded credentials or fake authentication success.

**Tests**

- `test/features/authentication/login_page_test.dart`
- `maestro/authentication/email_login.yaml`

**Acceptance criteria**

- [ ] Valid credentials route according to actual profile/eligibility state.
- [ ] Invalid credentials show understandable errors.
- [ ] Unconfirmed accounts receive confirmation guidance.
- [ ] Loading state prevents duplicate submissions.

---

### Google Authentication

**User story**

As a user, I want to continue with Google so that I can sign in or create an account quickly without a separate password.

**Preconditions**

- User is in `unauthenticated` state.

**Expected behavior**

- Tapping Continue with Google starts the OAuth flow.
- New users are routed to age eligibility / onboarding.
- Existing users with incomplete profiles resume onboarding.
- Existing complete and 18+ eligible users enter Discovery (`/discovery`).

**Alternative scenarios**

- Cancelling the Google OAuth sheet returns the user cleanly to the previous screen.

**Error scenarios**

- OAuth or network failure displays an understandable error message.

**Security requirements**

- No OAuth secrets in client code; post-auth routing must query actual backend profile state.

**Tests**

- `test/app/router/app_router_test.dart`
- `maestro/authentication/google_auth.yaml`

**Acceptance criteria**

- [ ] Cancellation returns to a coherent state without error.
- [ ] Existing complete users enter Discovery, not registration/onboarding.
- [ ] New/incomplete users follow the appropriate onboarding path.
