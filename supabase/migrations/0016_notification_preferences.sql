-- Per-user notification preferences persisted in Supabase.

create table if not exists public.notification_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  new_match boolean not null default true,
  messages boolean not null default true,
  likes_received boolean not null default true,
  app_news boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.notification_preferences enable row level security;

create policy notification_preferences_select_own
  on public.notification_preferences for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy notification_preferences_insert_own
  on public.notification_preferences for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy notification_preferences_update_own
  on public.notification_preferences for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
