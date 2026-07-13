-- Grant the Supabase-managed roles the base privileges each table needs.
--
-- 0001's `[api] auto_expose_new_tables` note documents the "new cloud default"
-- of NOT auto-exposing new entities, but the migration never adds the explicit
-- grants that model requires. Without them PostgREST returns 403 for every
-- authenticated request because the `authenticated` role has no SELECT/INSERT
-- on the underlying table, so RLS never even gets to evaluate. This migration
-- adds the minimum grants per table; RLS policies from 0001/0002 continue to
-- scope which rows each caller can touch.
--
-- Rationale per table:
--   profiles              — user reads/updates only their own row (RLS enforces).
--   categories            — shared reference data; authenticated can read.
--   diagnostic_sessions   — client-side scored, then inserted; owner reads.
--   linked_accounts       — owner-scoped CRUD (Mono linking UX).
--   transactions          — owner-scoped CRUD (manual + Mono-imported entries).
--   health_scores         — server-computed, client-read-only (writes stay with
--                           the service role via Edge Functions).
--   savings_goals         — owner-scoped CRUD.
--   goal_contributions    — owner-scoped CRUD.
--   loan_calculations     — owner-scoped CRUD (authenticated persistence path).

grant select, update on public.profiles to authenticated;
grant select on public.categories to authenticated;
grant select, insert on public.diagnostic_sessions to authenticated;
grant select, insert, update, delete on public.linked_accounts to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
grant select on public.health_scores to authenticated;
grant select, insert, update, delete on public.savings_goals to authenticated;
grant select, insert, update, delete on public.goal_contributions to authenticated;
grant select, insert, update, delete on public.loan_calculations to authenticated;
