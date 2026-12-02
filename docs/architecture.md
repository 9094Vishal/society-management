# Architecture

Chosen for one developer: one language for every screen, and no servers to
run.

```
 Phone app (Flutter)          Admin console (Flutter web)
 resident + guard roles       committee, manager
          \                       /
           \   packages/core      /   theme, translations, auth, models
            \                    /
             Supabase, Mumbai region (ap-south-1)
             ├─ Postgres + row-level security   every row scoped to a society
             ├─ Auth (phone OTP via Indian SMS provider, DLT templates)
             ├─ Realtime                       visitor approvals in seconds
             ├─ Storage                        visitor photos, documents
             └─ Edge Functions (TypeScript)    payment webhooks, SMS, push, jobs
                    │
                    ├─ Payment aggregator (Razorpay / Cashfree): money settles
                    │  straight to the society's bank account; we never hold it
                    ├─ SMS provider (MSG91 or similar)
                    └─ Firebase Cloud Messaging (push on Android and iOS)
```

## Decisions

| # | Decision | Why | Revisit when |
|---|---|---|---|
| 1 | **Flutter** for the phone app and the admin console | Already installed and one codebase. Good Hindi, Marathi and Gujarati text rendering. Builds for Android, iOS and web. | The admin console needs heavy data grids that Flutter web handles badly |
| 2 | **One phone app** with resident and guard roles, not two apps | Half the release work. The guard experience switches to large-target mode. | Guard tablets need kiosk lock-down (Android device-owner mode) |
| 3 | **Supabase** (managed Postgres) instead of a custom backend | No server code to write for CRUD. Row-level security enforces society isolation in the database itself. Realtime and auth are included. It is plain Postgres, so it can move to self-hosted or AWS RDS later. | Scale or compliance outgrows it; the database moves as is |
| 4 | **Business rules in Postgres** (constraints, triggers, security-definer functions) and Edge Functions for third-party calls | Rules that protect money and privacy hold however the data is reached | |
| 5 | **Money as bigint paise** | No rounding errors | |
| 6 | **Insert-only ledger and hash-chained audit log** | NFR-26 and FR-PLAT-08; auditors trust it | |
| 7 | **Riverpod** for state, **go_router** for navigation, ARB files for translations | Standard, well documented, testable | |
| 8 | **Database tests on an embedded Postgres** (`supabase/tests`) | No Docker on this machine; RLS must be tested, not assumed | |

## Repository layout

```
apps/mobile        Flutter phone app (resident and guard)
apps/admin         Flutter web console
packages/core      shared theme, translations (en, hi, mr, gu), auth, models
supabase/migrations  database schema, applied in filename order
supabase/seed.sql    demo society for development
supabase/tests       database security and accounting tests
docs/              scope, architecture, decisions
```

## Rules for every change

- Every new table gets `society_id`, RLS enabled, and a test in
  `supabase/tests/db.test.mjs` showing that another society cannot read it.
- Every new database function: `revoke execute ... from public, anon,
  authenticated`, then `grant` only to the role that needs it. Supabase grants
  new functions to everyone by default, and SECURITY DEFINER functions bypass
  RLS. The tests mirror Supabase's default grants to catch any that are missed.
- Permission checks in PL/pgSQL: wrap the condition in `coalesce(..., false)`.
  `if not (x or y)` does not raise when x or y is NULL (for example a role
  lookup that finds nothing), and that silently lets the caller through. Two
  such holes were caught by tests in sprint 4.
- Gate actions from the guard device carry a client id and the time they
  happened, and the server records each id once (`gate_ops`), so the
  offline queue can retry safely.
- Every user-facing string goes in `packages/core/lib/l10n/arb/app_en.arb`,
  with Hindi, Marathi and Gujarati added at the same time.
- No Aadhaar numbers, ever. No secrets in the apps: only the publishable
  key, with RLS doing the protecting. Service-role keys live only in Edge
  Functions.
