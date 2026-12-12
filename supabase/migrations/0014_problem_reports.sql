-- Problem / bug reports submitted from Settings -> Reportar un problema.

create table if not exists public.problem_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  category text not null check (char_length(trim(category)) between 1 and 80),
  details text not null check (char_length(trim(details)) between 10 and 500),
  include_diagnostics boolean not null default true,
  diagnostics jsonb,
  status text not null default 'open'
    check (status in ('open', 'in_review', 'resolved', 'closed')),
  created_at timestamptz not null default now()
);

create index if not exists idx_problem_reports_reporter
  on public.problem_reports (reporter_id, created_at desc);

alter table public.problem_reports enable row level security;

create policy problem_reports_insert_own
  on public.problem_reports for insert
  to authenticated
  with check ((select auth.uid()) = reporter_id);

create policy problem_reports_select_own
  on public.problem_reports for select
  to authenticated
  using ((select auth.uid()) = reporter_id);
