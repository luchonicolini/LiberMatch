-- Returns the authenticated user's blocked profiles (id + display_name)
-- without opening direct SELECT RLS on public.profiles.

create or replace function public.get_blocked_users()
returns table (
  blocked_id uuid,
  display_name text
)
language sql
security definer
set search_path = public
as $$
  select
    b.blocked_id,
    coalesce(nullif(trim(p.display_name), ''), 'Usuario bloqueado') as display_name
  from public.blocks b
  left join public.profiles p on p.id = b.blocked_id
  where b.blocker_id = (select auth.uid())
  order by b.created_at desc;
$$;

revoke all on function public.get_blocked_users() from public;
grant execute on function public.get_blocked_users() to authenticated;
