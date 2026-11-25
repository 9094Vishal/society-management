# Aangan: society management platform

"Aangan" is a working name. Ad-free, privacy-first society management for
India, piloting in Pune and Ahmedabad.

- Product requirements (BRD): https://claude.ai/artifact/Wxbjd4swhQs3WG3GFEs1CY
- Screen designs: https://claude.ai/artifact/T7tt63QJzy9CQDavY5VKGd
- [MVP scope and sprint plan](docs/mvp-scope.md)
- [Architecture and decisions](docs/architecture.md)

## Run it

You need Flutter 3.41+ and Node 20+.

```sh
flutter pub get                       # once, from the repo root

cd apps/mobile && flutter run         # phone app (Android emulator or device)
cd apps/admin  && flutter run -d chrome   # admin console
```

Without backend settings the apps start in **demo mode**: any valid 10-digit
mobile number works, and the OTP is `123456`.

To connect a Supabase project, copy `env/dev.example.json` to `env/dev.json`,
fill it in, and run with `--dart-define-from-file=../../env/dev.json`.

## Test it

```sh
flutter analyze                                  # from the repo root
cd packages/core && flutter test
cd apps/mobile && flutter test
cd supabase/tests && npm install && npm test     # database security tests, no Docker needed
```

## Database

Migrations are in `supabase/migrations`. To apply them to your hosted project:

```sh
npx supabase login
npx supabase link --project-ref <your-project-ref>
npx supabase db push
```

Then schedule the retention job in the SQL editor (needs the `pg_cron` extension):

```sql
select cron.schedule('purge-gate-data', '30 21 * * *', 'select purge_expired_gate_data()'); -- 03:00 IST
```
