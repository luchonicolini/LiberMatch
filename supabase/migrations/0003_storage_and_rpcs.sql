-- 0003_storage_and_rpcs.sql
-- Private Storage buckets + server-authoritative RPCs for swipes/matches and
-- anti-brigading report submission.

-- 1. Private Storage buckets (never public).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  (
    'profile-photos',
    'profile-photos',
    false,
    5242880, -- 5 MB
    array['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'verification-selfies',
    'verification-selfies',
    false,
    5242880, -- 5 MB
    array['image/jpeg', 'image/png']
  )
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Storage RLS: users may only upload/delete inside their own `{user_id}/` folder.
-- Reading other members' profile photos must happen via short-lived signed URLs
-- issued by a server Edge Function after checking blocks, 18+, and moderation_status.
create policy storage_profile_photos_insert_own
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.is_eligible_adult_user(auth.uid())
  );

create policy storage_profile_photos_select_own
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy storage_profile_photos_delete_own
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy storage_verification_selfies_insert_own
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'verification-selfies'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- 2. Server-authoritative swipe & mutual match creation.
create or replace function public.record_swipe(
  p_target_id uuid,
  p_decision text
)
returns uuid
language plpgsql
security definer
set search_path = public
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

  if not public.is_eligible_adult_user(v_actor_id) then
    raise exception 'User is not eligible (18+ and onboarding required).';
  end if;

  if v_actor_id = p_target_id then
    raise exception 'Cannot swipe on own profile.';
  end if;

  if p_decision not in ('like', 'pass') then
    raise exception 'Invalid swipe decision.';
  end if;

  if public.is_blocked_between(v_actor_id, p_target_id) then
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

-- 3. Server-authoritative report submission with rate-limiting & anti-brigading.
-- Never auto-bans or globally hides the reported profile.
create or replace function public.submit_report(
  p_target_id uuid,
  p_reason text,
  p_details text default null,
  p_also_block boolean default true
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_reporter_id uuid := auth.uid();
  v_account_age interval;
  v_daily_limit integer;
  v_recent_count integer;
begin
  if v_reporter_id is null then
    raise exception 'Authentication required.';
  end if;

  if v_reporter_id = p_target_id then
    raise exception 'Cannot report own profile.';
  end if;

  select now() - p.created_at into v_account_age
  from public.profiles p
  where p.id = v_reporter_id;

  if v_account_age is null then
    raise exception 'Profile required before submitting reports.';
  end if;

  -- Stricter daily cap for brand-new accounts (< 7 days) to mitigate brigading.
  v_daily_limit := case when v_account_age < interval '7 days' then 5 else 15 end;

  select count(*) into v_recent_count
  from public.reports r
  where r.reporter_id = v_reporter_id
    and r.created_at >= now() - interval '24 hours';

  if v_recent_count >= v_daily_limit then
    raise exception 'Daily report limit reached.';
  end if;

  insert into public.reports (reporter_id, target_id, reason, details)
  values (v_reporter_id, p_target_id, p_reason, nullif(trim(p_details), ''))
  on conflict (reporter_id, target_id) do nothing;

  if p_also_block then
    insert into public.blocks (blocker_id, blocked_id)
    values (v_reporter_id, p_target_id)
    on conflict (blocker_id, blocked_id) do nothing;
  end if;
end;
$$;
