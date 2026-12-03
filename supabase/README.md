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

## Edge Functions

- `functions/send-invites`: sends invite SMS. The database function
  `invites_to_send` decides who gets one, enforces one SMS per invite per 24
  hours and three in total, and writes the message; this function only delivers.
  It has **not been run yet** (no Deno on the dev machine). To try it:

  ```sh
  npx supabase functions deploy send-invites
  npx supabase secrets set SMS_PROVIDER=console INVITE_LINK=https://example.com/get
  ```

  With `console`, messages appear in the function logs instead of being sent.
  Switch to `SMS_PROVIDER=msg91` with `MSG91_AUTH_KEY` and `MSG91_TEMPLATE_ID`
  once the DLT template (variables `name`, `society`, `flat`, `link`) is
  approved, and check the request format against MSG91's current Flow API docs.
  The template secret is now `MSG91_INVITE_TEMPLATE_ID`.

- `functions/notify-visit`: the guard app calls it after logging a visitor.
  Push (Firebase Cloud Messaging) to every device in the flat; SMS if none
  got it. Needs `FCM_SERVICE_ACCOUNT` (the Firebase service-account JSON) and
  `MSG91_VISIT_TEMPLATE_ID` (variables `visitor`, `purpose`, `flat`).
  **Not run yet** either. Real-time approval in the app does not depend on it.

Shared SMS code is in `functions/_shared/sms.ts`.

- `functions/notify-alert`: SOS and alarms. Push on the "alarm" channel to
  guards and committee (everyone, for a society-wide alarm); SMS to people
  without a device and always to the raiser's emergency contacts. Needs
  `MSG91_ALERT_TEMPLATE_ID` (variables `kind`, `place`, `society`).
- `functions/jobs`: scheduled work, protected by the `CRON_SECRET` secret.
  Deploy it with `--no-verify-jwt` (pg_cron has no user login), then schedule
  it from the SQL editor (needs the `pg_cron` and `pg_net` extensions; keep
  the secret in Vault rather than in the command):

  ```sql
  -- Every minute: SMS for visitor requests unanswered after 30 seconds (NFR-06).
  select cron.schedule('visit-fallback', '* * * * *', $$
    select net.http_post(
      url := 'https://<project-ref>.supabase.co/functions/v1/jobs?job=fallback',
      headers := jsonb_build_object('x-cron-secret',
        (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')))
  $$);
  -- Daily at 03:00 IST: delete expired records and the photo files.
  select cron.schedule('retention', '30 21 * * *', $$
    select net.http_post(
      url := 'https://<project-ref>.supabase.co/functions/v1/jobs?job=retention',
      headers := jsonb_build_object('x-cron-secret',
        (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')))
  $$);
  ```

  This replaces the earlier `purge_expired_gate_data` schedule in the root
  README: the function now returns photo paths for the job to delete, so it
  must be called through `jobs`, not directly.

Shared push code is in `functions/_shared/push.ts`. None of the functions
has been run yet (no Deno on the dev machine).

## Payments (sprint 7)

- `functions/create-payment`: the resident's app calls it. The database
  (`start_online_payment`) checks the flat, the amount and that the society's
  own merchant account is active, and works out the fee; the function then
  creates a Razorpay Payment Link on that account. Secrets: `RAZORPAY_KEY_ID`,
  `RAZORPAY_KEY_SECRET`, `PAYMENT_RETURN_URL`.
- `functions/payment-webhook`: Razorpay calls it. Deploy with `--no-verify-jwt`
  and set `RAZORPAY_WEBHOOK_SECRET`; bodies without a valid signature are
  refused. Subscribe to `payment_link.paid`, `payment_link.expired` and
  `payment_link.cancelled`.
- Everything Razorpay-specific is in `functions/_shared/razorpay.ts`; moving to
  Cashfree means replacing that file. Its signature check and event parsing are
  tested (`tests/razorpay.test.mjs`); the HTTP call has not been run.
- Each society's merchant account is set during onboarding (service role):
  `insert into payment_accounts (society_id, merchant_account_id, status)
  values (..., 'acc_...', 'active');`
- `tests/locate_error.mjs` applies migrations one by one and prints where the
  first one fails: handy when every test fails with a syntax error.

## Dues reminders (sprint 8)

Schedule the third job every 15 minutes, like the others:

```sql
select cron.schedule('dues-reminders', '*/15 * * * *', $$
  select net.http_post(
    url := 'https://<project-ref>.supabase.co/functions/v1/jobs?job=reminders',
    headers := jsonb_build_object('x-cron-secret',
      (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')))
$$);
```

The database queues each bill's reminders on the days set per society
(default 3 days before, 1 and 7 days after the due date), sends each once,
and holds them back outside 09:00–20:00 IST. SMS goes only to flats whose
push did not arrive; it needs `MSG91_DUES_TEMPLATE_ID` (variables `society`,
`flat`, `amount`, `due`).

## Notices and helpdesk (sprint 9)

- `functions/broadcast-notice`: the admin console calls it after publishing a
  notice. Push to the notice's audience; an emergency notice uses the alarm
  channel (sounds in Do Not Disturb) and is also sent by SMS to everyone
  (`MSG91_EMERGENCY_TEMPLATE_ID`, variables `society`, `title`). IVR calls are
  not built: there is no voice provider yet.
- Add a fourth schedule for overdue complaints:
  `select cron.schedule('ticket-escalations', '*/15 * * * *', $$ ... jobs?job=escalations ... $$);`
  (same shape as the reminders job). Past the deadline a complaint goes to
  managers; past it by as long again, to the committee.
