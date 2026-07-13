-- diagnostic_sessions: allow authenticated users to insert their own row.
--
-- 0001's RLS block deliberately omits a client INSERT policy because the
-- original design assumed the score would be computed server-side by a public
-- Edge Function invoked during onboarding. The current app computes the score
-- client-side in `lib/features/onboarding/domain/diagnostic_scorer.dart` and
-- writes the row from the client at sign-up time; this policy makes that path
-- legal while keeping ownership scoped to the caller.
create policy "diagnostic_insert_own" on diagnostic_sessions
  for insert to authenticated with check (auth.uid() = profile_id);
