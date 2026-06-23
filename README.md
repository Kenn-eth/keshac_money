# Moneta

**Know your money.** A financial-health app for Nigerian adults — a 5-pillar
health score, a loan-APR calculator that exposes the true cost of Nigerian loan
apps, naira-inflation-aware savings, and an income model built for irregular,
multi-stream earners.

> Flutter + Supabase. This repository is the architecture scaffold — feature
> screens are not built yet.

## Stack

| Layer        | Choice                                                          |
| ------------ | -------------------------------------------------------------- |
| Mobile       | Flutter 3 · `go_router` · `flutter_riverpod`                   |
| Backend      | Supabase (Postgres, Auth, RLS, Realtime, Edge Functions)      |
| AI insights  | Anthropic Claude — server-side only, inside an Edge Function   |
| Integrations | Mono Connect (bank linking) · Termii (OTP) · Paystack (later) |
| Infra        | Codemagic (CI/CD) · OneSignal (push) · Sentry (errors)        |

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the folder layout and the
rationale behind it.

## Getting started

```sh
# 1. Configuration (publishable keys only — see the file's header)
cp .env.example .env        # fill in SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY / MONO_PUBLIC_KEY

# 2. Dependencies + code generation
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 3. Run
flutter run
```

The Plus Jakarta Sans fonts are already bundled under `assets/fonts/`.

### Backend

```sh
supabase start                       # local stack
supabase db reset                    # applies supabase/migrations/0001_init.sql

# Edge Function secrets (NOT in .env / not in the client bundle):
supabase secrets set ANTHROPIC_API_KEY=sk-ant-...
supabase functions deploy calculate-health-score
supabase functions deploy generate-insights
```

Wire `calculate-health-score` to a Database Webhook on `INSERT` into
`transactions` so the score recalculates on every new transaction.

## Open questions

These are under-specified in the brief and need a product decision before the
relevant module is built — see the matching note in the architecture brief
discussion:

1. **Health-score algorithm.** Pillar *definitions* are fixed, but the exact
   sub-weights, thresholds, and composite weighting are placeholders in
   `calculate-health-score`. Needs calibration with real data.
2. **`transaction` source vs method.** The brief's "manual | imported | cash"
   enum is modelled as two orthogonal axes (`source`: manual/imported;
   `method`: cash/bank). Confirm this split.
3. **Guest-diagnostic persistence.** Whether the guest score is held purely
   on-device until sign-up or persisted as an anonymous server row, and how it
   is claimed onto the new account.
4. **Diagnostic questions.** The exact ~10 questions and how each maps to a
   pillar input.
5. **Loan-APR inputs.** The precise fee fields to collect, and which "safer
   alternative" to benchmark against.
