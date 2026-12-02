-- 0001_initial_schema.sql
-- Initial LiberMatch PostgreSQL schema (MVP, Android-first).
-- Aligns with docs/PRODUCT.md, docs/SECURITY.md, and docs/ARCHITECTURE.md.

create extension if not exists pgcrypto;

-- Helper: evaluates 18+ eligibility consistently in Argentina timezone.
create or replace function public.is_at_least_18(p_birth_date date)
returns boolean
language sql
stable
as $$
  select p_birth_date is not null
    and p_birth_date <= ((now() at time zone 'America/Argentina/Buenos_Aires')::date - interval '18 years')::date;
$$;

-- Helper: keeps updated_at current.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- 1. Core user profiles (1:1 with auth.users).
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(trim(display_name)) between 1 and 60),
  birth_date date not null,
  city text not null default '' check (char_length(city) <= 80),
  distance_band text not null default 'five_to_10_km'
    check (distance_band in ('under_5_km', 'five_to_10_km', 'ten_to_25_km', 'same_city')),
  bio text not null default '' check (char_length(bio) <= 500),
  intentions text[] not null default '{}',
  interests text[] not null default '{}',
  is_onboarding_complete boolean not null default false,
  is_discovery_enabled boolean not null default true,
  is_verified boolean not null default false,
  is_founder_gold boolean not null default false,
  founder_gold_visible boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Server-side 18+ enforcement trigger on profiles.
create or replace function public.enforce_profile_adult_age()
returns trigger
language plpgsql
as $$
begin
  if not public.is_at_least_18(new.birth_date) then
    raise exception 'LiberMatch requires users to be at least 18 years old.'
      using errcode = 'check_violation';
  end if;
  -- Founder Gold is never visible unless the user actually holds the badge.
  if not new.is_founder_gold then
    new.founder_gold_visible := false;
  end if;
  return new;
end;
$$;

create trigger trg_profiles_enforce_adult_age
before insert or update on public.profiles
for each row execute function public.enforce_profile_adult_age();

create trigger trg_profiles_touch_updated_at
before update on public.profiles
for each row execute function public.touch_updated_at();

-- 2. Sensitive political affinity (strictly separated, revocable consent, no scoring).
create table if not exists public.profile_political_affinity (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  affinity_label text check (affinity_label is null or char_length(trim(affinity_label)) <= 80),
  consent_granted boolean not null default false,
  is_visible boolean not null default false,
  consent_updated_at timestamptz not null default now()
);

-- Effective revocation: revoking consent wipes affinity_label and hides visibility.
create or replace function public.enforce_affinity_consent()
returns trigger
language plpgsql
as $$
begin
  if not new.consent_granted then
    new.affinity_label := null;
    new.is_visible := false;
  end if;
  new.consent_updated_at := now();
  return new;
end;
$$;

create trigger trg_affinity_enforce_consent
before insert or update on public.profile_political_affinity
for each row execute function public.enforce_affinity_consent();

-- 3. Profile photos metadata (binaries live in private Storage bucket `profile-photos`).
create table if not exists public.profile_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  storage_path text not null,
  position smallint not null check (position between 0 and 5),
  moderation_status text not null default 'pending_review'
    check (moderation_status in ('pending_review', 'approved', 'rejected', 'removed')),
  created_at timestamptz not null default now(),
  unique (user_id, position)
);

create index if not exists idx_profile_photos_user_status
  on public.profile_photos (user_id, moderation_status, position);

-- 4. Discovery swipes (like / pass).
create table if not exists public.swipes (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  decision text not null check (decision in ('like', 'pass')),
  created_at timestamptz not null default now(),
  check (actor_id <> target_id),
  unique (actor_id, target_id)
);

create index if not exists idx_swipes_target_decision
  on public.swipes (target_id, decision);

-- 5. Mutual matches (created only by server-side RPC, canonical user_a < user_b).
create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  user_a uuid not null references public.profiles(id) on delete cascade,
  user_b uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  check (user_a < user_b),
  unique (user_a, user_b)
);

create index if not exists idx_matches_users on public.matches (user_a, user_b);

-- 6. Private chat messages (only between active match participants).
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 2000),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_messages_match_created
  on public.messages (match_id, created_at);

-- 7. User blocks (mutual isolation).
create table if not exists public.blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create index if not exists idx_blocks_blocked on public.blocks (blocked_id);

-- 8. Moderation reports (idempotent per reporter/target; never auto-bans).
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  reason text not null check (
    reason in (
      'inappropriate_photos',
      'harassment',
      'fake_profile',
      'spam_or_scam',
      'underage',
      'other'
    )
  ),
  details text check (details is null or char_length(details) <= 300),
  status text not null default 'pending_review'
    check (status in ('pending_review', 'reviewed', 'dismissed', 'actioned')),
  created_at timestamptz not null default now(),
  check (reporter_id <> target_id),
  unique (reporter_id, target_id)
);

create index if not exists idx_reports_target_status
  on public.reports (target_id, status, created_at);
