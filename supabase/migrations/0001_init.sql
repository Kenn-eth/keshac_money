-- Moneta — initial schema (Phase 1 + Phase 2 core).
--
-- Covers: profiles, the guest diagnostic, transactions, Mono-linked accounts,
-- spending categories, the 5-pillar health-score history, savings goals, and
-- loan APR calculations. Tips / budget / notifications land in migration 0002.
--
-- Row-Level Security: every user-owned table is owner-scoped via auth.uid().
-- Server-computed tables (health_scores) are written only by the service role
-- (Edge Functions); clients may read but never write them. Each policy block
-- below states its intent in a comment above the SQL.

-- =====================================================================
-- Extensions
-- =====================================================================
create extension if not exists "pgcrypto"; -- gen_random_uuid()

-- =====================================================================
-- Enums
-- =====================================================================

-- How a transaction record entered the system (data provenance).
create type transaction_source as enum ('manual', 'imported');

-- The payment medium. Kept ORTHOGONAL to source: a manually-logged record can
-- be cash or bank, and a Mono import is always bank. The brief asked for a
-- single "manual | imported | cash" enum; we split it into two axes because
-- conflating provenance with medium loses information (you could not represent
-- a manually-logged bank transfer, nor flag a Mono row the user knows was a
-- cash withdrawal). See the README "open questions" note.
create type transaction_method as enum ('cash', 'bank');

-- Money in vs money out. Mirrors Mono's debit/credit semantics:
-- credit = inflow/income, debit = outflow/expense.
create type transaction_direction as enum ('credit', 'debit');

-- Whether a category is an inflow or an outflow bucket.
create type category_kind as enum ('expense', 'income');

-- The five financial-health pillars (kept in sync with lib/core/constants).
create type pillar as enum ('spend', 'save', 'borrow', 'earn', 'plan');

create type linked_account_status as enum ('active', 'disconnected', 'reauth_required');

create type goal_status as enum ('active', 'completed', 'paused', 'cancelled');

-- What triggered a health-score recalculation (for auditing the trend line).
create type score_trigger as enum ('diagnostic', 'transaction', 'manual_recalc', 'bank_sync');

-- =====================================================================
-- updated_at trigger helper
-- =====================================================================
create or replace function set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- =====================================================================
-- profiles  (1:1 with auth.users)
-- =====================================================================
create table profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  email text,
  phone text, -- optional; verified via Termii OTP through Supabase Auth.
  currency text not null default 'NGN',
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profiles_set_updated_at
  before update on profiles
  for each row execute function set_updated_at();

-- Auto-create a profile row whenever a new auth user signs up.
create or replace function handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, phone)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data ->> 'full_name',
    new.phone
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();

alter table profiles enable row level security;

-- RLS: a user may read and update only their own profile. Inserts happen via
-- the handle_new_user trigger (service-definer), so no client insert policy.
create policy "profiles_select_own" on profiles
  for select using (auth.uid() = id);
create policy "profiles_update_own" on profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- =====================================================================
-- categories  (system reference data, seeded below)
-- =====================================================================
create table categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  label text not null,
  kind category_kind not null default 'expense',
  -- Drives the Spend pillar's essential-vs-discretionary ratio. NULL for
  -- income categories.
  is_essential boolean,
  icon text,
  sort_order int not null default 0,
  is_system boolean not null default true
);

alter table categories enable row level security;

-- RLS: categories are shared reference data — readable by any authenticated
-- user; only the service role seeds/edits them (no client write policy).
create policy "categories_select_all" on categories
  for select to authenticated using (true);

insert into categories (slug, label, kind, is_essential, sort_order) values
  ('transport',       'Transport',            'expense', true,  10),
  ('fuel',            'Fuel',                 'expense', true,  20),
  ('data_airtime',    'Data & Airtime',       'expense', true,  30),
  ('food_market',     'Food & Market',        'expense', true,  40),
  ('food_delivery',   'Eating Out & Delivery','expense', false, 50),
  ('rent',            'Rent',                 'expense', true,  60),
  ('utilities',       'Utilities & Bills',    'expense', true,  70),
  ('school_fees',     'School Fees',          'expense', true,  80),
  ('family_support',  'Family Support',       'expense', true,  90),
  ('healthcare',      'Healthcare',           'expense', true,  100),
  ('shopping',        'Shopping',             'expense', false, 110),
  ('entertainment',   'Entertainment',        'expense', false, 120),
  ('savings',         'Savings & Investments','expense', true,  130),
  ('loan_repayment',  'Loan Repayment',       'expense', true,  140),
  ('other_expense',   'Other',                'expense', false, 150),
  ('salary',          'Salary',               'income',  null,  200),
  ('business_income', 'Business Income',      'income',  null,  210),
  ('gig_income',      'Gig & Side Hustle',    'income',  null,  220),
  ('other_income',    'Other Income',         'income',  null,  230);

-- =====================================================================
-- diagnostic_sessions  (guest onboarding — value before sign-up)
-- =====================================================================
-- The ~10-question diagnostic runs unauthenticated. The score + insights are
-- computed by a public Edge Function and held on-device while in guest mode;
-- on sign-up the client attaches them by stamping profile_id. anon_token
-- correlates the guest session to the device before an account exists.
create table diagnostic_sessions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid references profiles (id) on delete cascade, -- NULL while guest.
  anon_token text, -- client-generated; used to claim the session at sign-up.
  answers jsonb not null,
  composite_score int not null check (composite_score between 0 and 100),
  pillar_scores jsonb not null, -- {spend,save,borrow,earn,plan} ints 0–100.
  insights jsonb not null default '[]', -- array of generated insight strings.
  created_at timestamptz not null default now()
);

create index diagnostic_sessions_profile_idx on diagnostic_sessions (profile_id);

alter table diagnostic_sessions enable row level security;

-- RLS intent: rows are created server-side by the public diagnostic Edge
-- Function (service role), so there is no anonymous client INSERT policy
-- (avoids unauthenticated write abuse). Once attached, the owner can read
-- their own session. Claiming a guest session (NULL -> profile_id) is done by
-- an authenticated RPC that checks the anon_token, not by a broad client
-- UPDATE policy.
create policy "diagnostic_select_own" on diagnostic_sessions
  for select using (auth.uid() = profile_id);

-- =====================================================================
-- linked_accounts  (Mono Connect)
-- =====================================================================
-- The Mono exchange-token flow runs server-side in an Edge Function; the
-- account auth token is never stored client-side. Only non-secret account
-- metadata lives here.
create table linked_accounts (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  mono_account_id text not null,
  institution_name text,
  account_name text,
  account_number_mask text, -- last 4 digits only.
  account_type text,
  balance numeric(14, 2),
  currency text not null default 'NGN',
  status linked_account_status not null default 'active',
  last_synced_at timestamptz,
  connected_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (profile_id, mono_account_id)
);

create index linked_accounts_profile_idx on linked_accounts (profile_id);

create trigger linked_accounts_set_updated_at
  before update on linked_accounts
  for each row execute function set_updated_at();

alter table linked_accounts enable row level security;

-- RLS: full owner-scoped CRUD (the disconnect action is a client delete/update).
create policy "linked_accounts_all_own" on linked_accounts
  for all using (auth.uid() = profile_id) with check (auth.uid() = profile_id);

-- =====================================================================
-- transactions
-- =====================================================================
create table transactions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  amount numeric(14, 2) not null check (amount >= 0), -- always positive.
  direction transaction_direction not null,
  category_id uuid references categories (id),
  source transaction_source not null,
  method transaction_method not null,
  description text,
  merchant text,
  occurred_at timestamptz not null default now(),
  linked_account_id uuid references linked_accounts (id) on delete set null,
  -- Mono's transaction id; unique per user for idempotent imports.
  mono_transaction_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (profile_id, mono_transaction_id)
);

create index transactions_profile_occurred_idx
  on transactions (profile_id, occurred_at desc);
create index transactions_profile_category_idx
  on transactions (profile_id, category_id);

create trigger transactions_set_updated_at
  before update on transactions
  for each row execute function set_updated_at();

alter table transactions enable row level security;

-- RLS: owner-scoped CRUD. Imports are written by the Mono sync Edge Function
-- using the service role, which bypasses RLS.
create policy "transactions_all_own" on transactions
  for all using (auth.uid() = profile_id) with check (auth.uid() = profile_id);

-- =====================================================================
-- health_scores  (5-pillar history — the trend line)
-- =====================================================================
-- One row per recalculation. The composite + five pillar columns make the
-- 3-month trend a simple time-series query; `details` carries the plain-
-- language explanation of WHY each pillar moved (the score must be tappable
-- and explainable). Rows are produced only by the deterministic scoring Edge
-- Function — clients never write here.
create table health_scores (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  composite_score int not null check (composite_score between 0 and 100),
  spend_score int not null check (spend_score between 0 and 100),
  save_score int not null check (save_score between 0 and 100),
  borrow_score int not null check (borrow_score between 0 and 100),
  earn_score int not null check (earn_score between 0 and 100),
  plan_score int not null check (plan_score between 0 and 100),
  -- {"spend": {"reason": "...", "inputs": {...}}, ...} for explainability.
  details jsonb not null default '{}',
  trigger score_trigger not null,
  computed_at timestamptz not null default now()
);

create index health_scores_profile_computed_idx
  on health_scores (profile_id, computed_at desc);

alter table health_scores enable row level security;

-- RLS: clients may READ their own score history; no client INSERT/UPDATE/
-- DELETE policy exists, so only the service-role Edge Function can write.
create policy "health_scores_select_own" on health_scores
  for select using (auth.uid() = profile_id);

-- =====================================================================
-- savings_goals
-- =====================================================================
create table savings_goals (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  name text not null,
  target_amount numeric(14, 2) not null check (target_amount > 0),
  current_amount numeric(14, 2) not null default 0 check (current_amount >= 0),
  target_date date,
  -- Cached computed monthly contribution toward the target.
  monthly_contribution numeric(14, 2),
  -- Optional Nigerian product suggestion surfaced with the goal (money-market
  -- fund, fixed-term savings) — a label only, no hard integration at MVP.
  suggested_product text,
  status goal_status not null default 'active',
  icon text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index savings_goals_profile_idx on savings_goals (profile_id);

create trigger savings_goals_set_updated_at
  before update on savings_goals
  for each row execute function set_updated_at();

alter table savings_goals enable row level security;

-- RLS: owner-scoped CRUD.
create policy "savings_goals_all_own" on savings_goals
  for all using (auth.uid() = profile_id) with check (auth.uid() = profile_id);

-- Individual deposits toward a goal — feeds the Save pillar and progress UI.
create table goal_contributions (
  id uuid primary key default gen_random_uuid(),
  goal_id uuid not null references savings_goals (id) on delete cascade,
  profile_id uuid not null references profiles (id) on delete cascade,
  amount numeric(14, 2) not null check (amount > 0),
  note text,
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index goal_contributions_goal_idx on goal_contributions (goal_id);

alter table goal_contributions enable row level security;

-- RLS: owner-scoped CRUD.
create policy "goal_contributions_all_own" on goal_contributions
  for all using (auth.uid() = profile_id) with check (auth.uid() = profile_id);

-- =====================================================================
-- loan_calculations  (the signature APR differentiator)
-- =====================================================================
-- Persisted calculations feed the Borrow pillar and let users compare lenders
-- over time. Guests use the calculator purely client-side (no row); we persist
-- only for authenticated users.
--
-- APR FORMULA (must be accurate and defensible — see loan calculator brief):
--   Let  P              = principal (amount actually received)
--        F              = total finance cost = total_repayment - P
--                         (all fees + interest + processing charges)
--        term_days      = full term in days
--   Periodic cost rate  r = F / P                      (cost over the term)
--   Nominal APR         = r * (365 / term_days)         (simple annualisation)
--   Effective APR (EAR) = (1 + r) ^ (365 / term_days) - 1
--                                                       (compounded — the TRUE
--                         annual cost, and the headline number we show because
--                         it exposes how punishing short-term roll-overs are)
-- Both are stored. effective_apr is the differentiator surfaced to the user.
create table loan_calculations (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  lender_name text,
  principal numeric(14, 2) not null check (principal > 0),
  -- Itemised so the breakdown is auditable: {"processing": 1500, "interest_pct": 15, ...}
  fees jsonb not null default '{}',
  term_days int not null check (term_days > 0),
  total_repayment numeric(14, 2) not null check (total_repayment >= principal),
  nominal_apr numeric(8, 4) not null,   -- e.g. 240.0000 (%)
  effective_apr numeric(8, 4) not null, -- compounded EAR (%)
  created_at timestamptz not null default now()
);

create index loan_calculations_profile_idx on loan_calculations (profile_id);

alter table loan_calculations enable row level security;

-- RLS: owner-scoped CRUD.
create policy "loan_calculations_all_own" on loan_calculations
  for all using (auth.uid() = profile_id) with check (auth.uid() = profile_id);
