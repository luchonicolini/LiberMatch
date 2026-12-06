-- Phase 5 Security Follow-up: Revoke anon EXECUTE on SECURITY DEFINER RPC
REVOKE EXECUTE ON FUNCTION public.get_community_profiles(uuid[], int) FROM anon;
