# MVP scope (confirmed 25 Nov 2026)

The BRD's MVP has 68 requirements and assumed a team of 16. This product is
being built by one person, so the MVP is split in two. Nothing is dropped;
the order changes.

- **Pilot release (44 requirements):** what 10 pilot societies need to run
  their gate, collect maintenance and talk to residents. Build Jan–Jul 2027.
- **Launch release (24 requirements):** the rest of the original MVP, built
  while the pilot runs, before societies start paying.

Requirement IDs are the BRD's. "Partial" means the pilot ships the part
named and the rest moves to the launch release.

## Pilot release: build 4 Jan – 31 Jul 2027

| Area | Requirements | Pilot cut |
|---|---|---|
| Platform | FR-PLAT-01, 02, 04, 05, 06, 08, 09, 10, 11 | 01 partial: phone OTP for everyone; email login comes later. 02 partial: 7 roles (owner, tenant, family, guard, manager, committee, admin). 05 partial: push plus SMS fallback, with WhatsApp later. 09 partial: CSV/Excel export. 10 partial: privacy notice, consent records, and access/erasure requests by in-app form, handled by hand. |
| Setup | FR-SET-01, 02, 03, 04 | We onboard pilot societies ourselves; self-serve setup comes later. |
| Residents | FR-RES-01, 02, 03 | |
| Gate | FR-GATE-01 to 09 | All nine. The gate is what residents use every day. |
| Billing | FR-BILL-01, 02, 03, 04, 06, 07, 08, 09, 10 | 02 partial: choose pilot societies below the GST threshold, so no GST invoices yet. 09 partial: advance, partial and opening balances only; credit notes and refunds later. 03: Maharashtra and Gujarat rules only. |
| Accounting | FR-ACC-01, 05 | 01 partial: the double-entry ledger runs underneath, and every invoice and receipt posts to it, but there are no accounting screens yet. 05 partial: Excel export; the society's accountant keeps their own books during the pilot. |
| Communication | FR-COM-01, 04 | Notices and emergency broadcast. |
| Helpdesk | FR-HELP-01, 02, 03 | 02 partial: the manager assigns by hand, and SLA timers and escalation run automatically. |
| Dashboard | FR-PORT-01 | |
| Integrations | FR-INT-01, 02 | 02 partial: SMS only. |

## Launch release: build during the pilot, Aug – Oct 2027

| Area | Requirements |
|---|---|
| Platform | FR-PLAT-03 custom roles, FR-PLAT-12 help centre; the rest of 01, 05, 09 and 10 |
| Setup | FR-SET-05 in-app payment onboarding, 06 go-live checklist, 07 migration assistant, 08 state rule packs |
| Residents | FR-RES-04 tenant records, 05 move-in/out |
| Gate | FR-GATE-10 cabs and services, 11 child exit alert, 12 watchlist |
| Billing | FR-BILL-05 AutoPay, 11 owner/tenant split; GST invoices; credit notes and refunds |
| Accounting | FR-ACC-02 expenses, 03 bank reconciliation, 04 reports, 05 Tally export, 06 GST, 07 TDS, 08 petty cash |
| Communication | FR-COM-02 polls, 03 documents, 05 discussion groups |
| Helpdesk | FR-HELP-04 chargeable jobs, 05 analytics |
| Integrations | WhatsApp and IVR (rest of FR-INT-02) |

**Risk:** one person building 24 requirements while supporting 10 pilot
societies is the tightest part of the plan. If it slips, paid launch moves
from Nov 2027 to about Feb 2028. Decide at gate G3 (end of pilot). The
cheapest fix is part-time help on accounting from Aug 2027.

## Non-functional changes for the pilot

| NFR | Pilot | Full version by |
|---|---|---|
| NFR-06 fallback to IVR | SMS fallback only | Launch |
| NFR-07 disaster recovery in a second region | Daily backups and point-in-time recovery in Mumbai | Launch |
| NFR-08 25,000 societies | Not a pilot concern; the schema is indexed per society | Phase 2 |
| NFR-13 third-party VAPT | Own security review and database tests | Before paid launch, required |
| NFR-23 observability | Supabase logs plus Sentry crash reports | Launch |

Everything else applies from day one, especially NFR-09 (society isolation,
tested in `supabase/tests`), NFR-15 (no Aadhaar), NFR-16 (data in India) and
NFR-26 (insert-only ledger, tested).

## Sprint plan (two-week sprints)

| Sprint | Dates (2027) | Goal |
|---|---|---|
| 0 | 4 – 15 Jan | Supabase project in Mumbai, SMS provider, payment sandbox, store accounts. Project skeleton (done). |
| 1 | 18 – 29 Jan | Memberships and society switching; admin creates the society, blocks and units; Excel import (**built early, 25 Nov 2026**) |
| 2 | 1 – 12 Feb | Member invites by SMS link, unit profiles, directory with privacy settings (**built early, 26 Nov 2026**; SMS delivery waits for DLT approval; flat documents move to the sprint that adds file storage) |
| 3 | 15 – 26 Feb | Guard logs a visitor; the resident approves in real time with push (**built early, 26 Nov 2026**: real-time approval and SMS fallback; the phone's push connection waits for a Firebase project) |
| 4 | 1 – 12 Mar | Pre-approval codes, deliveries, daily help, guard offline mode (**built early, 26 Nov 2026**; QR scanning and face/card entry later) |
| 5 | 15 – 26 Mar | Vehicles, SOS, retention job, multiple gates (**built early, 3 Dec 2026**, plus the NFR-06 SMS fallback job) |
| 6 | 29 Mar – 9 Apr | Billing heads, invoice runs, ledger posting (**built early, 3 Dec 2026**; GST invoices and credit notes in the launch release) |
| 7 | 12 – 23 Apr | Online payment (sandbox), webhook, receipts, allocation (**built early, 3 Dec 2026**; not yet run against a real sandbox) |
| 8 | 26 Apr – 7 May | Interest and late fees, reminders, defaulter list, cash and cheque entry (**built early, 3 Dec 2026**; Gujarat interest ceiling 18% pending legal review) |
| 9 | 10 – 21 May | Notices, emergency broadcast, helpdesk (**built early, 3 Dec 2026**; emergency IVR not built, no voice provider) |
| 10 | 24 May – 4 Jun | Committee dashboard, exports, privacy centre, audit-log view |
| 11–12 | 7 Jun – 2 Jul | Translation review, accessibility, security review, load test |
| Beta | Jul | One or two friendly societies; store releases; payment aggregator live KYC |
| Pilot | Aug – Oct | 6 Pune + 4 Ahmedabad societies |

## Start these now: they have waiting times

1. **SMS sender ID and templates under TRAI DLT** (OTP and alerts). Approval
   takes days to weeks, and OTP login cannot work in production without it.
2. **Payment aggregator sandbox** (Razorpay or Cashfree; both offer split
   settlement to the society's own bank account). Live approval needs a
   registered business entity.
3. **Google Play Console and Apple Developer accounts.** An organisation
   account needs a D-U-N-S number, which takes up to a few weeks.
4. **Supabase project** in the Mumbai region (ap-south-1). Use the Pro plan
   before the pilot for daily backups and point-in-time recovery.
