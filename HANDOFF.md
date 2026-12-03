# Handoff: continue work on another PC

Start here when you pick up this project on a new machine (or in a new Claude
Code session). Ask Claude: "Read HANDOFF.md and continue from where we left off."

Last updated: 3 Dec 2026

## What this project is

**Aangan** (working name): an ad-free, privacy-first (DPDP) society management
platform for India. Built solo with Claude Code. The owner makes all tech
decisions; Claude proposed the MVP split on request.

- Product requirements (BRD, Claude Doc): https://claude.ai/artifact/Wxbjd4swhQs3WG3GFEs1CY
  — read its "Open decisions & next steps" section first.
- Screen designs (Design canvas): https://claude.ai/artifact/T7tt63QJzy9CQDavY5VKGd
  — 11 artboards; brand teal `#0F5C55`, Inter + Noto Sans Devanagari/Gujarati.
- Research notes: `research_notes/Society management platform India/`
- MVP scope + sprint plan: [docs/mvp-scope.md](docs/mvp-scope.md)
- Architecture + decisions: [docs/architecture.md](docs/architecture.md)

## Key decisions (already made, don't re-open)

- Launch cities: Pune and Ahmedabad (Gujarat); third city not chosen yet
  (Mumbai–Thane or Surat). Languages: English, Hindi, Marathi, Gujarati.
- Targets: mid-size (100–500 homes) and small societies via a free tier.
- Pricing proposal: free up to 50 homes, then ₹15 / ₹25 per home per month.
  Never hold residents' money (payment aggregator settles to society account).
- MVP = 68 BRD requirements split into **pilot release (44)** and
  **launch release (24)**. Requirement IDs (FR-*/NFR-*) are the traceability baseline.
- Stack: Flutter + Supabase (Mumbai region, Postgres with RLS).
  - `apps/mobile` — resident + guard in one app
  - `apps/admin` — admin web console
  - `packages/core` — shared code
  - `supabase/migrations` — SQL migrations
  - `supabase/tests` — DB security tests using embedded-postgres (no Docker needed)
- No Aadhaar storage; data stays in India; ledger is insert-only.

## Where we are

- Sprint 0 skeleton: done.
- **Sprint 1 built early (25 Nov 2026):** society setup (blocks, units),
  Excel import, member invites, membership switching.
- **Sprint 2 built early (26 Nov 2026):** invites by SMS (Edge Function
  `send-invites`, not yet deployed or run), committee approval of people
  residents add, "My flat" (people, vehicles, pets), opt-in directory with a
  separate phone choice. Also fixed: rows could pair a flat from one society
  with another society's id (composite foreign keys now prevent it).
- **Sprint 3 built early (26 Nov 2026):** guard logs walk-in visitors (flat
  search, purpose, optional photo/phone/vehicle); resident approves, denies or
  says "leave at gate" in real time (pop-up while the app is open); guard
  lets in / marks exit, or records an answer given by phone. Guards can no
  longer edit visits directly; every change goes through `guard_visit_action`.
  Edge Function `notify-visit` (push + SMS fallback) written, not yet run.
- **Sprint 4 built early (26 Nov 2026):** pre-approval codes (one visit or
  up to 90 days), delivery rules per flat (ask / leave at gate / let in) and
  parcel hand-over, daily help with one permanent code per person across
  flats, attendance for employers, police verification set by the committee
  (admin "Daily help" page), and a guard mode that works offline: codes are
  checked on the device, actions queue and sync once (server `gate_ops`).
  Fixed two permission holes caused by NULL checks (see architecture rules).
- **Sprint 5 built early (3 Dec 2026):** gate rules (which visitors each
  gate takes, vehicles allowed, open/closed; each guard device picks its
  gate), vehicle in/out logs that recognise residents' cars offline, SOS from
  residents (SOS / medical / fire / security) and society-wide alarms from
  guards with live acknowledge/resolve, up to 3 emergency contacts per
  person, retention per society (records 30–365 days, photos 7–90), and the
  `jobs` Edge Function: SMS fallback after 30 s (NFR-06) and nightly deletion
  of expired records and photo files. Admin console has a Gates page.
  Bug caught by tests: the purge returned null photo paths (RETURNING gives
  the new value), so photo files would never have been deleted.
- **Sprint 6 built early (3 Dec 2026):** billing heads (fixed, per sq ft,
  non-occupancy as % of service charges for tenanted flats; Maharashtra 10%
  cap enforced), invoice runs (preview, draft, issue; 1/3/6/12 months),
  invoice numbers per financial year (INV/2026-27/0001), ledger posting
  (receivable per flat, each head to its income or fund account), one-off
  charges, dues per flat for the committee, and the resident Dues tab with
  real balance and bills. Admin console has a Billing page.
- **Sprint 7 built early (3 Dec 2026):** online payment through Razorpay
  Payment Links on each society's own merchant account (we never hold money),
  fee shown first (UPI never surcharged; card/net-banking fee chosen by the
  society), part payments and advances, signed webhook recording each payment
  once with a receipt (RCP/2026-27/0001), ledger posting (bank or cash; fees
  the society absorbs to 5500 bank charges), settlement of the oldest bills
  first, advances used by the next bill, and office entry of cash, cheque and
  bank transfers. Waiting on a Razorpay (or Cashfree) sandbox to run it.
- **Sprint 8 built early (3 Dec 2026):** simple interest on unpaid charges
  (never on interest; Maharashtra 12% cap, 18% ceiling elsewhere until legal
  review), grace period, one late fee per overdue bill, each charge recorded
  against its bill so days are never billed twice, one draft at a time;
  defaulter list with manual reminders (one a day per flat), scheduled
  reminders (3 days before, 1 and 7 after, 09:00-20:00 IST only), real
  dashboard figures (collection, overdue, flats overdue), "overdue since" for
  residents. Dates now always show the year.
- **Sprint 9 built early (3 Dec 2026):** notices to everyone, chosen blocks
  or chosen roles (the database enforces who can see each), read receipts,
  pinning; emergency broadcast (alarm push + SMS to all; no IVR); helpdesk
  with categories and SLA deadlines, assign / start / resolve / close with a
  rating / reopen, every step logged, photos, escalation to managers then
  the committee. Bug caught by tests: a null assignee let anyone act on an
  unassigned complaint (NULL trap again; fixed with coalesce).
- **Watch:** one mobile test run failed once (13 of 14) and could not be
  reproduced in 16 reruns. If it recurs, capture the output with
  `flutter test --reporter expanded`.
- **Push still to connect on the phone:** create a Firebase project, add
  `google-services.json` / `GoogleService-Info.plist`, add `firebase_messaging`,
  and replace `NoopPushService` (packages/core/lib/src/push/push_service.dart).
  Android builds need `flutter doctor --android-licenses` accepted first.
  Project: create two, `aangan-dev` (now, for testing) and a production one
  once the brand is decided. Register Android app `com.aangan.aangan_mobile`
  and iOS app `com.aangan.aanganMobile` (these ids are permanent once the app
  is published, so rename them first if the brand changes).
- **Next: Sprint 10** — committee dashboard, exports, privacy centre, audit-log
  view. See the sprint table in docs/mvp-scope.md.

Long-lead items to start in parallel (see docs/mvp-scope.md): TRAI DLT SMS
sender ID, Razorpay/Cashfree sandbox, Play/Apple developer accounts (D-U-N-S),
Supabase Mumbai project.

## Setting up the new PC

Needs Flutter 3.41+ and Node 20+.

```sh
git clone https://github.com/9094Vishal/society-management.git
cd society-management
flutter pub get
cd apps/mobile && flutter run            # demo mode: any 10-digit number, OTP 123456
cd apps/admin  && flutter run -d chrome
cd supabase/tests && npm install && npm test
```

`env/dev.json` (Supabase URL + publishable key) is **not in git**. Copy
`env/dev.example.json` to `env/dev.json` and fill it in on each machine.

## Claude Code memory on the new PC

Claude's memory from the first PC is not synced. This file replaces it — tell
Claude to read HANDOFF.md at the start of the session. Update this file at the
end of each work session (what was built, what's next) and push it.
