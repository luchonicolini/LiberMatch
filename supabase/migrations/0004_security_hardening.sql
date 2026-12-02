-- 0004_security_hardening.sql
-- Fixes Supabase security advisor findings:
-- 1. Sets immutable search_path on all public functions.
-- 2. Revokes anon execution on SECURITY DEFINER RPCs.
-- 3. Moves internal RLS helper functions out of exposed `public` schema into `private`.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, service_role;

-- 1. Pin search_path on all helper & trigger functions.
alter function public.is_at_least_18(date) set search_path = public;
alter function public.touch_updated_at() set search_path = public;
alter function public.enforce_profile_adult_age() set search_path = public;
alter function public.enforce_affinity_consent() set search_path = public;
alter function public.protect_server_profile_flags() set search_path = public;

-- 2. Lock down RPCs so `anon` cannot call them.
revoke all on function public.record_swipe(uuid, text) from public, anon;
grant execute on function public.record_swipe(uuid, text) to authenticated;

revoke all on function public.submit_report(uuid, text, text, boolean) from public, anon;
grant execute on function public.submit_report(uuid, text, text, boolean) to authenticated;

-- 3. Create internal RLS helpers in `private` schema (not exposed via PostgREST).
create or replace function private.is_eligible_adult_user(p_uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = p_uid
      and p.is_onboarding_complete = true
      and public.is_at_least_18(p.birth_date)
  );
$$;

create or replace function private.is_blocked_between(p_u1 uuid, p_u2 uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.blocks b
    where (b.blocker_id = p_u1 and b.blocked_id = p_u2)
       or (b.blocker_id = p_u2 and b.blocked_id = p_u1)
  );
$$;

revoke all on function private.is_eligible_adult_user(uuid) from public, anon;
grant execute on function private.is_eligible_adult_user(uuid) to authenticated;

revoke all on function private.is_blocked_between(uuid, uuid) from public, anon;
grant execute on function private.is_blocked_between(uuid, uuid) to authenticated;

-- Update RLS policies to reference `private.*` helpers instead of `public.*`.
drop policy if exists profiles_select_community on public.profiles;
create policy profiles_select_community
  on public.profiles for select
  to authenticated
  using (
    auth.uid() <> id
    and private.is_eligible_adult_user(auth.uid())
    and is_onboarding_complete = true
    and is_discovery_enabled = true
    and public.is_at_least_18(birth_date)
    and not private.is_blocked_between(auth.uid(), id)
  );

drop policy if exists affinity_select_visible_community on public.profile_political_affinity;
create policy affinity_select_visible_community
  on public.profile_political_affinity for select
  to authenticated
  using (
    auth.uid() <> user_id
    and consent_granted = true
    and is_visible = true
    and private.is_eligible_adult_user(auth.uid())
    and not private.is_blocked_between(auth.uid(), user_id)
  );

drop policy if exists photos_select_approved_community on public.profile_photos;
create policy photos_select_approved_community
  on public.profile_photos for select
  to authenticated
  using (
    auth.uid() <> user_id
    and moderation_status = 'approved'
    and private.is_eligible_adult_user(auth.uid())
    and not private.is_blocked_between(auth.uid(), user_id)
  );

drop policy if exists photos_insert_own on public.profile_photos;
create policy photos_insert_own
  on public.profile_photos for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and moderation_status = 'pending_review'
    and private.is_eligible_adult_user(auth.uid())
  );

drop policy if exists matches_select_participant on public.matches;
create policy matches_select_participant
  on public.matches for select
  to authenticated
  using (
    (auth.uid() = user_a or auth.uid() = user_b)
    and private.is_eligible_adult_user(auth.uid())
    and not private.is_blocked_between(user_a, user_b)
  );

drop policy if exists messages_select_participant on public.messages;
create policy messages_select_participant
  on public.messages for select
  to authenticated
  using (
    exists (
      select 1
      from public.matches m
      where m.id = match_id
        and (auth.uid() = m.user_a or auth.uid() = m.user_b)
        and not private.is_blocked_between(m.user_a, m.user_b)
    )
  );

drop policy if exists messages_insert_participant on public.messages;
create policy messages_insert_participant
  on public.messages for insert
  to authenticated
  with check (
    auth.uid() = sender_id
    and private.is_eligible_adult_user(auth.uid())
    and exists (
      select 1
      from public.matches m
      where m.id = match_id
        and (auth.uid() = m.user_a or auth.uid() = m.user_b)
        and not private.is_blocked_between(m.user_a, m.user_b)
    )
  );

drop policy if exists storage_profile_photos_insert_own on storage.objects;
create policy storage_profile_photos_insert_own
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
    and private.is_eligible_adult_user(auth.uid())
  );

-- Now drop the exposed `public` copies of those internal helpers.
drop function if exists public.is_eligible_adult_user(uuid);
drop function if exists public.is_blocked_between(uuid, uuid);

-- Update RPCs to call `private.*` helpers.
create or replace function public.record_swipe(
  p_target_id uuid,
  p_decision text
)
returns uuid
language plpgsql
security definer
set search_path = public, private
as $$
declare
  v_actor_id uuid := auth.uid();
  v_match_id uuid;
  v_user_a uuid;
  v_user_b uuid;
begin
  if v_actor_id is null then
    raise exception 'Authentication required.';
  end if;

  if not private.is_eligible_adult_user(v_actor_id) then
    raise exception 'User is not eligible (18+ and onboarding required).';
  end if;

  if v_actor_id = p_target_id then
    raise exception 'Cannot swipe on own profile.';
  end if;

  if p_decision not in ('like', 'pass') then
    raise exception 'Invalid swipe decision.';
  end if;

  if private.is_blocked_between(v_actor_id, p_target_id) then
    raise exception 'Interaction not permitted.';
  end if;

  insert into public.swipes (actor_id, target_id, decision)
  values (v_actor_id, p_target_id, p_decision)
  on conflict (actor_id, target_id)
  do update set decision = excluded.decision, created_at = now();

  if p_decision = 'like' and exists (
    select 1
    from public.swipes s
    where s.actor_id = p_target_id
      and s.target_id = v_actor_id
      and s.decision = 'like'
  ) then
    v_user_a := least(v_actor_id, p_target_id);
    v_user_b := greatest(v_actor_id, p_target_id);

    insert into public.matches (user_a, user_b)
    values (v_user_a, v_user_b)
    on conflict (user_a, user_b) do nothing
    returning id into v_match_id;

    if v_match_id is null then
      select m.id into v_match_id
      from public.matches m
      where m.user_a = v_user_a and m.user_b = v_user_b;
    end if;
  end if;

  return v_match_id;
end;
$$;
