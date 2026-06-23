# Moneta — Architecture

## Layout: feature-first

The project is **feature-first** (each MVP feature owns a vertical slice) over a
shared `core/` and `app/` foundation. With ~10 feature modules that map almost
one-to-one onto the MVP phases, feature-first keeps everything for one capability
(its data access, domain logic, and screens) in a single directory, so a module
can be built, tested, and reasoned about in isolation. A layer-first layout
(`lib/data`, `lib/domain`, `lib/presentation`) would scatter every feature across
three trees and force wide edits for any single change — the wrong trade-off for
an app whose roadmap is organised by feature.

Inside each feature, a light **data / domain / presentation** split keeps the
Riverpod providers, models, and widgets separated without ceremony.

```
lib/
├── main.dart                     # entrypoint → bootstrap()
├── bootstrap.dart                # init dotenv, Supabase, OneSignal, Sentry; runApp
├── app/
│   ├── app.dart                  # MaterialApp.router (theme + go_router)
│   ├── theme/
│   │   ├── app_colors.dart       # the only place hex values live
│   │   ├── app_spacing.dart      # spacing + radius scale
│   │   ├── app_typography.dart   # Plus Jakarta Sans text theme
│   │   └── app_theme.dart        # assembles light/dark ThemeData
│   └── router/
│       ├── app_routes.dart       # route path/name constants
│       └── app_router.dart       # go_router graph (Provider)
├── core/                         # cross-cutting, feature-agnostic
│   ├── config/env.dart           # typed .env access (publishable keys only)
│   ├── supabase/supabase_providers.dart  # client + auth providers
│   ├── constants/pillars.dart    # the 5-pillar enum
│   ├── error/failure.dart        # sealed Failure type
│   └── utils/money.dart          # naira formatting
├── features/
│   ├── onboarding/               # diagnostic + account creation (Phase 1)
│   ├── dashboard/                # home (Phase 1)
│   ├── transactions/             # manual + imported logging (Phase 1)
│   ├── health_score/             # live score + trend (Phase 2)
│   ├── bank_linking/             # Mono connect + trust UX (Phase 2)
│   ├── savings_goals/            # goal tracker (Phase 2)
│   ├── loan_calculator/          # APR differentiator (Phase 2)
│   ├── tips/                     # tips feed (Phase 3)
│   ├── budget/                   # auto-derived budget (Phase 3)
│   └── notifications/            # push prefs (Phase 3)
│       └── {data,domain,presentation}/
└── shared/
    ├── widgets/                  # reusable UI (buttons, score ring, …)
    └── extensions/

supabase/
├── migrations/0001_init.sql      # schema + RLS + triggers + seed categories
└── functions/
    ├── _shared/cors.ts
    ├── calculate-health-score/   # deterministic scoring (service role)
    └── generate-insights/        # Claude call (server-side only)

assets/fonts/                     # bundled Plus Jakarta Sans (OFL)
```

## State management — Riverpod

`flutter_riverpod` is the single solution for both app state and server data.
Async/server reads use `FutureProvider` / `StreamProvider`; Supabase realtime
subscriptions surface as `StreamProvider`s. Feature data layers use the
code-generated `@riverpod` syntax (`riverpod_generator` + `build_runner`); core
infrastructure (the Supabase client, the router) uses plain top-level providers
so bootstrap has no code-gen dependency.

## Where the score is computed

The 5-pillar engine is a **deterministic Supabase Edge Function**
(`calculate-health-score`), triggered on every transaction write via a Database
Webhook. It writes one row per recalculation to `health_scores` using the
service role; clients only read the history (enforced by RLS). Natural-language
insights come from a second Edge Function (`generate-insights`) that calls the
Anthropic API server-side — the Flutter client never holds the Anthropic key.

## Data model

See `supabase/migrations/0001_init.sql`. Tables: `profiles`,
`diagnostic_sessions`, `categories`, `linked_accounts`, `transactions`,
`health_scores`, `savings_goals`, `goal_contributions`, `loan_calculations`.
Every user-owned table is owner-scoped via `auth.uid()`; `health_scores` is
read-only to clients (written only by the scoring function).
