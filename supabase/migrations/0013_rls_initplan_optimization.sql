-- 0013_rls_initplan_optimization.sql
-- Wrap auth.uid() in (select auth.uid()) across public RLS policies so
-- PostgreSQL evaluates it once per query (InitPlan) instead of per row.

ALTER POLICY blocks_delete_own ON public.blocks
  USING ((select auth.uid()) = blocker_id);

ALTER POLICY blocks_insert_own ON public.blocks
  WITH CHECK (((select auth.uid()) = blocker_id) AND (blocker_id <> blocked_id));

ALTER POLICY blocks_select_own ON public.blocks
  USING ((select auth.uid()) = blocker_id);

ALTER POLICY matches_delete_participant ON public.matches
  USING (((select auth.uid()) = user_a) OR ((select auth.uid()) = user_b));

ALTER POLICY matches_select_participant ON public.matches
  USING (
    (((select auth.uid()) = user_a) OR ((select auth.uid()) = user_b))
    AND private.is_eligible_adult_user((select auth.uid()))
    AND (NOT private.is_blocked_between(user_a, user_b))
  );

ALTER POLICY messages_insert_participant ON public.messages
  WITH CHECK (
    ((select auth.uid()) = sender_id)
    AND private.is_eligible_adult_user((select auth.uid()))
    AND (EXISTS (
      SELECT 1 FROM public.matches m
      WHERE m.id = messages.match_id
        AND (((select auth.uid()) = m.user_a) OR ((select auth.uid()) = m.user_b))
        AND (NOT private.is_blocked_between(m.user_a, m.user_b))
    ))
  );

ALTER POLICY messages_select_participant ON public.messages
  USING (
    EXISTS (
      SELECT 1 FROM public.matches m
      WHERE m.id = messages.match_id
        AND (((select auth.uid()) = m.user_a) OR ((select auth.uid()) = m.user_b))
        AND (NOT private.is_blocked_between(m.user_a, m.user_b))
    )
  );

ALTER POLICY photos_delete_own ON public.profile_photos
  USING ((select auth.uid()) = user_id);

ALTER POLICY photos_insert_own ON public.profile_photos
  WITH CHECK (
    ((select auth.uid()) = user_id)
    AND (moderation_status = 'pending_review'::text)
    AND private.is_eligible_adult_user((select auth.uid()))
  );

ALTER POLICY photos_select_approved_community ON public.profile_photos
  USING (
    ((select auth.uid()) <> user_id)
    AND (moderation_status = 'approved'::text)
    AND private.is_eligible_adult_user((select auth.uid()))
    AND (NOT private.is_blocked_between((select auth.uid()), user_id))
  );

ALTER POLICY photos_select_own ON public.profile_photos
  USING ((select auth.uid()) = user_id);

ALTER POLICY affinity_delete_own ON public.profile_political_affinity
  USING ((select auth.uid()) = user_id);

ALTER POLICY affinity_insert_own ON public.profile_political_affinity
  WITH CHECK ((select auth.uid()) = user_id);

ALTER POLICY affinity_select_own ON public.profile_political_affinity
  USING ((select auth.uid()) = user_id);

ALTER POLICY affinity_select_visible_community ON public.profile_political_affinity
  USING (
    ((select auth.uid()) <> user_id)
    AND (consent_granted = true)
    AND (is_visible = true)
    AND private.is_eligible_adult_user((select auth.uid()))
    AND (NOT private.is_blocked_between((select auth.uid()), user_id))
  );

ALTER POLICY affinity_update_own ON public.profile_political_affinity
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

ALTER POLICY profiles_insert_own ON public.profiles
  WITH CHECK (
    ((select auth.uid()) = id)
    AND (is_verified = false)
    AND (is_founder_gold = false)
  );

ALTER POLICY profiles_select_own ON public.profiles
  USING ((select auth.uid()) = id);

ALTER POLICY profiles_update_own ON public.profiles
  USING ((select auth.uid()) = id)
  WITH CHECK ((select auth.uid()) = id);

ALTER POLICY reports_select_own ON public.reports
  USING ((select auth.uid()) = reporter_id);

ALTER POLICY swipes_select_own ON public.swipes
  USING ((select auth.uid()) = actor_id);
