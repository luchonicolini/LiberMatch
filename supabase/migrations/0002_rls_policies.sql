-- 0002_rls_policies.sql
-- Row Level Security policies (deny by default, granular per operation).

-- Security-definer helpers for RLS checks.
create or replace function public.is_eligible_adult_user(p_uid uuid)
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

create or replace function public.is_blocked_between(p_u1 uuid, p_u2 uuid)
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

-- Enable RLS on all exposed tables.
alter table public.profiles enable row level security;
alter table public.profile_political_affinity enable row level security;
alter table public.profile_photos enable row level security;
alter table public.swipes enable row level security;
alter table public.matches enable row level security;
alter table public.messages enable row level security;
alter table public.blocks enable row level security;
alter table public.reports enable row level security;

-- 1. profiles
create policy profiles_select_own
  on public.profiles for select
  to authenticated
  using (auth.uid() = id);

create policy profiles_select_community
  on public.profiles for select
  to authenticated
  using (
    auth.uid() <> id
    and public.is_eligible_adult_user(auth.uid())
    and is_onboarding_complete = true
    and is_discovery_enabled = true
    and public.is_at_least_18(birth_date)
    and not public.is_blocked_between(auth.uid(), id)
  );

create policy profiles_insert_own
  on public.profiles for insert
  to authenticated
  with check (
    auth.uid() = id
    and is_verified = false
    and is_founder_gold = false
  );

create policy profiles_update_own
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Note: server-managed flags (is_verified, is_founder_gold) should not be
-- escalated by the client; enforce immutability via trigger if client updates directly.
create or replace function public.protect_server_profile_flags()
returns trigger
language plpgsql
as $$
begin
  if auth.role() = 'authenticated' then
    new.is_verified := old.is_verified;
    new.is_founder_gold := old.is_founder_gold;
  end if;
  return new;
end;
$$;

create trigger trg_profiles_protect_server_flags
before update on public.profiles
for each row execute function public.protect_server_profile_flags();

-- 2. profile_political_affinity
create policy affinity_select_own
  on public.profile_political_affinity for select
  to authenticated
  using (auth.uid() = user_id);

create policy affinity_select_visible_community
  on public.profile_political_affinity for select
  to authenticated
  using (
    auth.uid() <> user_id
    and consent_granted = true
    and is_visible = true
    and public.is_eligible_adult_user(auth.uid())
    and not public.is_blocked_between(auth.uid(), user_id)
  );

create policy affinity_insert_own
  on public.profile_political_affinity for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy affinity_update_own
  on public.profile_political_affinity for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy affinity_delete_own
  on public.profile_political_affinity for delete
  to authenticated
  using (auth.uid() = user_id);

-- 3. profile_photos
create policy photos_select_own
  on public.profile_photos for select
  to authenticated
  using (auth.uid() = user_id);

create policy photos_select_approved_community
  on public.profile_photos for select
  to authenticated
  using (
    auth.uid() <> user_id
    and moderation_status = 'approved'
    and public.is_eligible_adult_user(auth.uid())
    and not public.is_blocked_between(auth.uid(), user_id)
  );

create policy photos_insert_own
  on public.profile_photos for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and moderation_status = 'pending_review'
    and public.is_eligible_adult_user(auth.uid())
  );

create policy photos_delete_own
  on public.profile_photos for delete
  to authenticated
  using (auth.uid() = user_id);

-- 4. swipes (prefer using record_swipe RPC; direct read/insert restricted to actor).
create policy swipes_select_own
  on public.swipes for select
  to authenticated
  using (auth.uid() = actor_id);

-- 5. matches (read & unmatch only by participants; creation strictly via server RPC).
create policy matches_select_participant
  on public.matches for select
  to authenticated
  using (
    (auth.uid() = user_a or auth.uid() = user_b)
    and public.is_eligible_adult_user(auth.uid())
    and not public.is_blocked_between(user_a, user_b)
  );

create policy matches_delete_participant
  on public.matches for delete
  to authenticated
  using (auth.uid() = user_a or auth.uid() = user_b);

-- 6. messages (only active match participants, non-blocked).
create policy messages_select_participant
  on public.messages for select
  to authenticated
  using (
    exists (
      select 1
      from public.matches m
      where m.id = match_id
        and (auth.uid() = m.user_a or auth.uid() = m.user_b)
        and not public.is_blocked_between(m.user_a, m.user_b)
    )
  );

create policy messages_insert_participant
  on public.messages for insert
  to authenticated
  with check (
    auth.uid() = sender_id
    and public.is_eligible_adult_user(auth.uid())
    and exists (
      select 1
      from public.matches m
      where m.id = match_id
        and (auth.uid() = m.user_a or auth.uid() = m.user_b)
        and not public.is_blocked_between(m.user_a, m.user_b)
    )
  );

-- 7. blocks
create policy blocks_select_own
  on public.blocks for select
  to authenticated
  using (auth.uid() = blocker_id);

create policy blocks_insert_own
  on public.blocks for insert
  to authenticated
  with check (auth.uid() = blocker_id and blocker_id <> blocked_id);

create policy blocks_delete_own
  on public.blocks for delete
  to authenticated
  using (auth.uid() = blocker_id);

-- 8. reports (read own reports; submission via submit_report RPC).
create policy reports_select_own
  on public.reports for select
  to authenticated
  using (auth.uid() = reporter_id);
