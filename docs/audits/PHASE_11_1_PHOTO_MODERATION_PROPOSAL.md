# Phase 11.1 — Minimum Viable Photo Moderation Proposal (`PRIV-02`)

**Status:** Design-Only Proposal (No DB migrations or runtime implementation in Phase 11.1)  
**Target Finding:** `PRIV-02 (Low)` — Photo moderation has `pending_review` / `approved` / `rejected` / `removed` states, but no complete moderation UI or automation in this repository.

## 1. Current Baseline

- `supabase/functions/profile-photos/index.ts` validates JWT, 18+ requirement, magic bytes, strips EXIF/GPS/XMP metadata, uploads to the private `profile-photos` bucket using `service_role`, and inserts rows into `public.profile_photos` with `moderation_status = 'pending_review'`.
- `public.profile_photos` already models `moderation_status` (`pending_review`, `approved`, `rejected`, `removed`), while Discovery and public profile reads should only expose `approved` photos.
- Missing piece: an operational moderation workflow to transition `pending_review` photos to `approved` or `rejected`.

## 2. Minimum Viable Moderation Architecture

1. **Moderator Role & RLS / Edge Function Boundary**
   - Add an explicit `moderator` (or `admin`) claim/role check in a dedicated Edge Function `moderate-photo` using `service_role` only after verifying the caller's moderator role in `auth.users` / `app_metadata`.
   - Never expose `service_role` or broad `profile_photos` `UPDATE` policies to regular `authenticated` users.
2. **Moderation Queue & Actions**
   - **Queue query:** Fetch `profile_photos` where `moderation_status = 'pending_review'` ordered by `created_at ASC`, returning signed short-lived URLs (e.g., 5 minutes) for review.
   - **Actions:** `approve` (`moderation_status = 'approved'`) or `reject` (`moderation_status = 'rejected'`, optional `rejection_reason`).
   - **Auditability:** Record `reviewed_by`, `reviewed_at`, and `decision` in a `moderation_events` log table.
3. **User Feedback in Flutter**
   - Show a clear badge on the user's own profile photos (`En revisión` / `Rechazada`) so users understand why a newly uploaded photo is not yet visible in Discovery.
   - Allow users to delete or replace `rejected` photos.

## 3. Rollout Plan (Deferred to Post-Audit / Beta Prep)

1. Migration: add `reviewed_by`, `reviewed_at`, `rejection_reason` columns and `moderation_events` audit table.
2. Edge Function: implement `moderate-photo` with strict `moderator` role verification.
3. Optional automation: hook an image-safety classifier webhook before human review for obvious violations.
4. Flutter UI: display `pending_review` / `rejected` status badges on the user's own photo management screen.
