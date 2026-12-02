-- 0005_chat_realtime_and_read.sql
-- Enables Supabase Realtime for chat messages and adds a secure RPC to mark
-- incoming messages as read without exposing message body updates via RLS.

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'messages'
  ) then
    alter publication supabase_realtime add table public.messages;
  end if;
end;
$$;

create or replace function public.mark_messages_read(p_match_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, private
as $$
declare
  v_uid uuid := auth.uid();
  v_updated integer;
begin
  if v_uid is null then
    raise exception 'Authentication required.';
  end if;

  if not private.is_eligible_adult_user(v_uid) then
    raise exception 'User is not eligible (18+ and onboarding required).';
  end if;

  if not exists (
    select 1
    from public.matches m
    where m.id = p_match_id
      and (m.user_a = v_uid or m.user_b = v_uid)
      and not private.is_blocked_between(m.user_a, m.user_b)
  ) then
    raise exception 'Match not accessible.';
  end if;

  update public.messages
  set read_at = now()
  where match_id = p_match_id
    and sender_id <> v_uid
    and read_at is null;

  get diagnostics v_updated = row_count;
  return v_updated;
end;
$$;

revoke all on function public.mark_messages_read(uuid) from public, anon;
grant execute on function public.mark_messages_read(uuid) to authenticated;
