# Database

- `migrations/`: schema, applied in filename order by `npx supabase db push`.
  Never edit a migration that has been applied to a shared project; add a new one.
- `seed.sql`: demo society (Pune, 40 flats) for development projects only.
- `tests/`: runs every migration and the seed on a throwaway Postgres, then
  checks society isolation, resident and guard permissions, the insert-only
  ledger, the audit hash chain and retention. Run `npm install && npm test`.

The test harness fakes the parts of Supabase the schema uses (`auth.uid()`,
the `authenticated` role, the realtime publication). Anything else
Supabase-specific needs checking on a real project too.
