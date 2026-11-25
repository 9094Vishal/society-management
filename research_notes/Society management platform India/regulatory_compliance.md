# Indian legal, regulatory and tax compliance map for a residential society management platform (status as of 25 Nov 2026)

Scope: resident app, gate security and visitor management, maintenance billing with online collection, society accounting, community communication. Status means the law in force on 2026-11-25. Proposed or unconfirmed items are labelled PROPOSED or UNVERIFIED.

Research note: the shared web-search budget ran out partway through this task. I verified some topics only partly. These are RERA text, the apartment-ownership acts of other states, income-tax mutuality case law, e-invoicing thresholds, fire, lift and STP rules, SPDI Rules text, and the MCC treatment of maintenance payments on credit cards. Each of these is listed under Gaps rather than stated as fact.

---

## 1. DPDP Act 2023 and DPDP Rules 2025: status, timeline, obligations, penalties and cross-border rules, and how they apply to visitor logs, guard photos, domestic-help records, CCTV and resident directories. Is the society the fiduciary and the platform the processor?

### Takeaway
The DPDP Rules were notified on 13–14 Nov 2025, and the regime is phased. Only the Board and definitions provisions applied from Nov 2025. The consent-manager provisions started on 13 Nov 2026. The core duties of data fiduciaries (notice, consent, security, breach reporting, retention, children, rights) and the penalties start on 13 May 2027. MeitY's January 2026 proposal to bring this forward to 12 months has not been gazetted, and the Data Protection Board still has no members. For a society platform, the society or RWA is normally the Data Fiduciary for gate, billing and register data, and the platform is its Data Processor. The platform becomes a fiduciary in its own right, alone or jointly, for anything it uses for its own purposes, such as resident accounts across societies, analytics, marketing or fintech cross-sell. Until May 2027, IT Act s.43A and the SPDI Rules remain the operative baseline.

### Cited Findings

**Enactment, notification and phased commencement**
- Parliament enacted the DPDP Act on 11 Aug 2023. MeitY says the DPDP Rules 2025 were notified on 14 Nov 2025 after consultations that drew 6,915 inputs. — [PIB explainer, 17 Nov 2025](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)
- Gazette instruments, all dated 13 Nov 2025:
  - Act commencement: G.S.R. 843(E).
  - DPDP Rules: G.S.R. 846(E). The draft was published on 3 Jan 2025.
  - Establishment of the Data Protection Board: G.S.R. 844(E).
  - Board fixed at four members: G.S.R. 845(E).
  - A corrigendum, G.S.R. 892(E) of 10 Dec 2025, made seven clerical fixes and did not change any commencement date.
  - Source: [ConsentOS notification tracker, reviewed 20 Nov 2026](https://consentos.in/learn/dpdp-rules-notification-status/)
  - Date conflict: the Gazette date is 13 Nov 2025 but PIB says the Rules were notified on 14 Nov 2025. Trackers count the deadlines from 13 Nov ([ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/)). A Delhi Government IT annexure gives the consent-manager date as 14 Nov 2026 ([Delhi IT Dept annexure](https://it.delhi.gov.in/sites/default/files/IT/generic_multiple_files/annexure-i.pdf)).
- Phasing of the Rules:
  - Immediately: Rules 1, 2 and 17–21 (definitions and the Board).
  - After one year: Rule 4 (consent managers).
  - After 18 months: Rules 3, 5–16, 22 and 23.
  - Sources: [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)
  - Calendar dates: 13 Nov 2025, 13 Nov 2026 and 13 May 2027 ([ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/)).
- Phasing of the Act:
  - From 13 Nov 2025: s.2 and ss.18–26 (the Board).
  - From 13 Nov 2026: s.6(9) (consent managers) and s.27(1)(d).
  - From 13 May 2027: ss.3–5, 6(1)–(8) and (10), 7–17 (fiduciary obligations and principal rights) and ss.28–34 (penalties).
  - Sources: [ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/); [Wikipedia: DPDP Act](https://en.wikipedia.org/wiki/Digital_Personal_Data_Protection_Act,_2023), which describes "all remaining provisions" as commencing on 13 May 2027.
- PROPOSED, not in force: on 23 Jan 2026 MeitY told industry it wanted to speed up implementation, with comments due by 4 Feb 2026. The proposals were:
  - Cut the compliance window from 18 to 12 months, moving the deadline from 13 May 2027 to 13 Nov 2026.
  - Make Significant Data Fiduciary (SDF) notification effective immediately.
  - Enforce SDF cross-border restrictions under Rules 13(4) and 15 immediately.
  - Bring the s.17(2) exemption power into force immediately.
  - Apply the Rule 8(3) retention requirements within 90 days.
  - The article is internally inconsistent on whether the 12-month cut applies to all fiduciaries or only SDFs.
  - Source: [S.S. Rana & Co., 13 Feb 2026](https://ssrana.in/articles/meity-plans-to-cut-short-dpdp-compliance-timeline-and-notify-cross-border-restrictions-for-sdfs/)
- Status of that proposal: it had not been gazetted as of 20 Nov 2026, and no SDF notification had been issued ([ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/); see also [Seclore](https://www.seclore.com/fundamentals/dpdp-rules-2025-compliance-guide/)). One outlier site says "DPDP Rules 2026" were notified with mandatory SCCs ([CyberSecureToday](https://cybersecuretoday.com/article/india-dpdp-rules-2026-sdf-cross-border-data-flow-algorithmic-audit-mandate)). No other source corroborates this, so treat it as unreliable.
- Enforcement body:
  - The Board was established in law, but as of 1 Aug 2026 it had no Chairperson and no Members ([LiveLaw](https://www.livelaw.in/articles/india-data-protection-board-established-law-543751); [LiveLaw](https://www.livelaw.in/lawschool/articles/compliance-without-court-what-dpdpa-board-vacancy-means-may2027-549463)).
  - MeitY invited applications for the Chairperson and Member posts in 2026 ([IndianTelevision](https://indiantelevision.com/regulators/meity-invites-applications-for-chairperson-and-members-of-data-protection-board-of-india/)).
  - On 7 Oct 2026 the Centre reportedly told the Kerala High Court that the Board is "constituted but not yet functional" ([ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/)).
  - The Board is designed to be digital-first: complaints are filed online and appeals go to TDSAT ([PIB explainer](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)).

**Definitions and grounds for processing**
- Key definitions ([PIB explainer](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)):
  - Data Fiduciary: "An entity that decides why and how personal data is processed, either alone or with others."
  - Data Processor: "Any entity that processes personal data on behalf of a Data Fiduciary."
  - Data Principal: includes a child's parent or lawful guardian.
- A child is a person under 18 ([PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)).
- Processing needs a lawful purpose plus consent given after a notice, and consent can be withdrawn. PRS lists four "legitimate uses" that need no consent ([PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)):
  - data voluntarily provided by the individual for a specified purpose;
  - government benefits or services;
  - medical emergencies;
  - employment.
- The Act covers only digital personal data. It has no separate category of sensitive data, and it has no "contractual necessity" or "legitimate interests" basis ([Wikipedia: DPDP Act](https://en.wikipedia.org/wiki/Digital_Personal_Data_Protection_Act,_2023)).
- Exemption: data principals' rights and fiduciaries' obligations (except data security) do not apply to processing for preventing or investigating offences, or for enforcing legal rights or claims ([PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)).

**Obligations under the Rules (mostly in force from 13 May 2027)**
- **Notice (Rule 3):** the notice must stand alone and be clear and plain. It must itemise the personal data and the specific purposes and goods or services. It must explain how to withdraw consent, how to exercise rights and how to complain to the Board. — [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [SCC Online](https://www.scconline.com/blog/post/2025/12/26/digital-personal-data-protection-rules-2025-key-highlights/). Notices must be in English and also available in the 22 Eighth Schedule languages. Wikipedia says notices must be available "in all 22 languages" ([Wikipedia: DPDP Act](https://en.wikipedia.org/wiki/Digital_Personal_Data_Protection_Act,_2023)). dComply says English by default, with the 22 languages "on request" ([dComply](https://dpdpa.dcomply.in/rules/); this site mislabels some rule numbers, so treat it with caution).
- **Consent managers (Rule 4, in force from 13 Nov 2026):** must be incorporated in India with a net worth of at least ₹2 crore. They need certified interoperability, conflict-of-interest governance, record-keeping for seven years, and Board approval for any change of control. — [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)
- **Security safeguards (Rule 6):**
  - Minimum measures: encryption, masking or tokenisation, access controls, logging with monitoring and review, and backups for continuity.
  - Logs (and, per Baker Botts, personal data) must be kept for at least one year to detect unauthorised access.
  - Contracts with processors must include these safeguards.
  - Sources: [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)
- **Breach intimation (Rule 7):**
  - Each affected Data Principal must be told "without delay." The notice covers the nature, extent, timing and likely impact of the breach, mitigation steps, safety steps the person can take, and a contact.
  - The Board must be told without delay, with a detailed report within 72 hours of becoming aware. The Board can extend this deadline.
  - Sources: [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading); [SCC Online](https://www.scconline.com/blog/post/2025/12/26/digital-personal-data-protection-rules-2025-key-highlights/)
  - This is separate from CERT-In's 6-hour reporting duty ([dComply](https://dpdpa.dcomply.in/rules/)).
- **Retention and erasure (Rule 8 and Third Schedule):**
  - Data must be erased once the purpose is served.
  - The Third Schedule names e-commerce entities and social-media intermediaries with at least 2 crore users in India, and online-gaming intermediaries with at least 50 lakh users. For them, the purpose is deemed served after 3 years of inactivity, and the user must get a 48-hour warning before erasure.
  - All fiduciaries must keep processing logs and associated traffic data for at least one year.
  - Sources: [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)
  - Processors must follow the fiduciary's deletion instructions ([SCC Online](https://www.scconline.com/blog/post/2025/12/26/digital-personal-data-protection-rules-2025-key-highlights/)).
- **Contact point (Rule 9):** the business contact of the DPO or another authorised person must be published prominently on the website or app ([SCC Online](https://www.scconline.com/blog/post/2025/12/26/digital-personal-data-protection-rules-2025-key-highlights/)).
- **Children (s.9; Rules 10 and 12; Fourth Schedule):**
  - Parental consent must be verifiable. Acceptable methods are reliable identity or age details the fiduciary already holds, or a virtual token or DigiLocker. — [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act); [The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)
  - Tracking, behavioural monitoring and targeted advertising directed at children are barred, as is processing that harms a child's well-being ([Wikipedia: DPDP Act](https://en.wikipedia.org/wiki/Digital_Personal_Data_Protection_Act,_2023); [PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)).
  - Fourth Schedule Part A exempts certain classes of fiduciary: clinical and mental-health establishments, healthcare and allied professionals, educational institutions, creches and day-care, and transport engaged by those institutions.
  - Fourth Schedule Part B exempts certain purposes: exercising powers in a child's interest; subsidies, benefits, certificates and permits; email-only child accounts; **determining a child's real-time location for safety**; keeping harmful content inaccessible; and confirming a user is not a child. In each case processing is limited to what is necessary. — [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act)
  - PIB summarises the exceptions as "essential services such as healthcare, education or real-time safety" ([PIB explainer](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)).
- **Significant Data Fiduciaries (Rule 13):** an annual DPIA and audit, with significant findings reported to the Board, and due diligence on algorithms. On a committee's recommendation, the government can require specified personal data and traffic data to stay in India. — [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act)
- **Rights (Rule 14):** principals can seek access, correction, updating and erasure, and can nominate someone to act for them. Fiduciaries must publish how to exercise these rights and respond **within 90 days**. — [PIB explainer](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf); [Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act)
- **Cross-border transfers (s.16, Rule 15):**
  - Transfers are allowed except to countries the government restricts by notification, i.e. a negative list ([PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)).
  - Rule 15 lets the government impose requirements by general or special order where data is made available to a foreign State. No specific requirements have been issued yet ([Baker Botts](https://ourtake.bakerbotts.com/post/102lund/india-notifies-final-rules-for-digital-data-protection-act)).
  - Section 16 and Rule 15 start on 13 May 2027 ([Mondaq, Sept 2026](https://www.mondaq.com/india/data-protection/1844060/cross-border-data-transfers-under-indias-dpdp-act-rules-restrictions-and-compliance-roadmap-for-2027)).
- **Government information demands (Rule 23):** the government can require fiduciaries or intermediaries to furnish information, and can bar them from telling the principal where security is involved ([The Leaflet](https://theleaflet.in/amp/story/explainer/indias-new-digital-personal-data-protection-rules-2025-a-detailed-reading)).

**Penalties**
- Maximum penalties ([PIB explainer](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)):
  - up to ₹250 crore for failing to maintain reasonable security safeguards;
  - up to ₹200 crore each for failing to notify the Board or affected individuals of a breach, and for breaching children's obligations;
  - up to ₹50 crore for any other violation.
- Breaching a data principal's own duties carries ₹10,000 ([PRS](https://prsindia.org/billtrack/digital-personal-data-protection-bill-2023)).
- The penalty sections (ss.28–34) start on 13 May 2027 ([ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/)).

### Inferences

**Who is the fiduciary?**
- **Society or RWA as Data Fiduciary.** The society (co-operative housing society, apartment owners' association or registered RWA) decides why and how resident, visitor, staff and CCTV data is processed for security, billing and statutory registers. That fits the DF definition. Whether an unincorporated RWA counts as a "person" under s.2 is UNVERIFIED, because I could not retrieve the Act text. The Act and the PIB explainer use "entity," and Maharashtra CHSs are registered bodies, so a registered society or association most likely qualifies.
- **Platform as Data Processor** for processing it does on the society's instructions: hosting visitor logs, generating bills, keeping registers. This requires a written processor contract. Rule 6 expects the contract to carry the security controls, and Rule 8 expects processors to follow deletion instructions.
- **Platform as independent or joint fiduciary** wherever it decides purposes itself. Examples:
  - resident app accounts that work across societies;
  - visitor or "frequent guest" profiles reused across societies;
  - product analytics, model training, advertising or marketplace cross-sell;
  - credit, rent or fintech offers;
  - guard and staff identity databases shared across clients.

  The words "alone or with others" in the definition make joint fiduciary status plausible when the platform sets defaults that societies merely switch on.
- **Recommended architecture:** tag every data category with its fiduciary, either society or platform. Ship a standard Data Processing Agreement covering purpose, retention, sub-processors, breach SLA and deletion. Run separate notices and consent flows for any processing the platform does as a fiduciary.

**How the rules apply to specific data (obligations bite from 13 May 2027 unless compressed)**
- **Visitor logs (name, phone, flat visited, purpose, vehicle number, times, OTP):**
  - Give a Rule 3 notice at the point of collection, for example on the guard tablet screen, by SMS or WhatsApp link, or on gate signage with a QR code, in English and a local language.
  - The lawful basis is either consent or the "voluntarily provided for a specified purpose" legitimate use. The exact wording of s.7(a) was not retrieved.
  - Keep the data only for the security purpose. The one-year minimum for logs and traffic data under Rules 6 and 8 points to a default retention of at least 12 months, then automatic erasure or anonymisation.
  - Do not reuse visitor phone numbers for marketing.
- **Guard-captured visitor photos and face images:** these are personal data. DPDP has no sensitive-data tier, but photos used for biometric matching are likely "biometric information" under the SPDI Rules until IT Act s.43A is displaced (see Section 5). Store them encrypted with role-based access, purge them on a short schedule after the one-year floor, and avoid face recognition unless there is explicit consent and a clear need.
- **Domestic help and staff records (ID, address, photo, police-verification status, attendance, flats served, resident ratings):**
  - The "employment" legitimate use may cover the society's own employees, such as guards and housekeeping hired directly. It does not obviously cover helpers employed by individual residents, so use notice and consent in the helper's language.
  - Resident ratings of domestic workers raise accuracy, correction and fairness risks.
  - Do not store full Aadhaar numbers or copies (see Section 5).
- **CCTV, including cloud video management or ANPR:** footage is digital personal data, so the society needs signage and app notices, a retention period, and a procedure for access requests. Disclosures to police can rely on the offence-prevention and investigation exemption. If the platform hosts footage, it is the processor and its CERT-In duties apply.
- **Resident directories:** make visibility opt-in and field by field. Default to name and flat only, with phone numbers hidden. Exclude children unless a parent consents verifiably. Log who accessed the directory.
- **Children:** any resident-app account for a user under 18 needs verifiable parental consent. "Child exit or entry alerts" to parents amount to tracking a child. They may fit the Fourth Schedule Part B purpose of "real-time location for safety," but that needs legal confirmation. Behavioural analytics and ads aimed at minors must be disabled.
- **Breach runbook:** the platform must report to CERT-In within 6 hours (Section 5). It must also alert the society quickly enough for the society, as fiduciary, to inform residents "without delay" and send its 72-hour report to the Board. The DPA should set a breach-notice SLA of a few hours.
- **SDF risk:** low, since no SDF has been notified. A very large platform holding payment data and children's data could be designated later and would then face DPIAs, audits and possible localisation.
- **Cross-border:** transfers are not restricted today. Even so, hosting in India is effectively required because of RBI payment-data localisation and CERT-In's rule that logs stay in India (Sections 2 and 5).
- **Interim position (Nov 2026 to May 2027):** DPDP's main duties and penalties are not yet enforceable. Enterprise and RWA buyers are likely to demand DPDP-ready features now. Meanwhile s.43A and the SPDI Rules still apply to the platform as a body corporate, and the consent-manager regime is live but optional.

### Gaps
- I could not retrieve the full text of the DPDP Act or Rules. MeitY returned HTTP 403, and the eGazette copy failed with a TLS error. Unverified as a result:
  - the exact s.2(s) "person" definition and whether it covers associations of persons;
  - the exact s.7 legitimate-use wording, including s.7(a) "has not indicated objection";
  - the s.8(1) language making the fiduciary liable for its processors;
  - the s.10(1) SDF criteria (volume and sensitivity of data, risk to rights, sovereignty, electoral democracy, State security, public order) and the s.10(2) duties (DPO based in India, independent auditor);
  - the penalty amounts of ₹150 crore (SDF duties) and for breach of voluntary undertakings.
- Whether s.44(2) of the DPDP Act, which is believed to omit IT Act s.43A, takes effect on 13 May 2027. Sources say "all remaining provisions" start then, but I did not see the commencement notification text.
- Whether the Rule 6 and Rule 8 one-year floor covers the personal data itself or only logs and traffic data. Secondary sources differ slightly.
- No regulator guidance or law-firm commentary specific to RWAs, visitor management or CCTV under DPDP was found.

---

## 2. Payments: RBI Payment Aggregator rules (does the platform need PA authorisation?), escrow, merchant KYC for societies, payment-data localisation, e-mandates/UPI AutoPay, the BBPS housing-society category, credit cards for rent or maintenance, and MDR

### Takeaway
RBI's Sept 2025 Payment Aggregator Directions, updated as of 11 Nov 2026, define a PA as anyone who aggregates customer payments for merchants and settles the funds to them. A platform that pools maintenance money in its own account and then pays societies is doing PA business. It would need RBI authorisation: an Indian company with ₹15 crore net worth at application and ₹25 crore by year three, plus escrow, FIU-IND registration and CERT-In-empanelled audits. The practical route is to act as a technology layer on authorised PAs or banks. Each society is KYC-onboarded as a merchant, and funds settle from the PA's escrow straight to the society's own bank account.

Other payment rules shape the product:
- Payment data must be stored only in India (2018).
- Under RBI's 2026 e-mandate framework, recurring debits up to ₹15,000 need no extra authentication, with 24-hour pre-debit notices.
- BBPS (Bharat Connect) has a "Housing Society Maintenance" category.
- Fintechs dropped credit-card rent payments to non-merchant landlords after Sept 2025. Card issuers charge about 1% on rent paid through third-party apps.
- Zero MDR on UPI has ended for large merchants. A reported 0.4% MDR, capped at ₹300, applies to UPI P2M payments above ₹2,000 from 15 Oct 2026, which affects how society collections are priced.

### Cited Findings

**RBI (Regulation of Payment Aggregators) Directions, 2025.** Unless marked otherwise, all points in this block come from the [RBI Master Direction page](https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12896).
- **Identity and updates:**
  - Reference RBI/DPSS/2025-26/141; CO.DPSS.POLC.No.S-633/02-14-008/2025-26. Issued 15 Sept 2025 and effective immediately.
  - Consolidates PA-Online, PA-Physical and PA-Cross Border, replacing the 2020, 2021 and 2023 guidelines. See also the [RBI press release](https://website.rbi.org.in/web/rbi/-/press-releases/rbi-issues-the-reserve-bank-of-india-regulation-of-payment-aggregators-directions-2025).
  - The page says "Updated as on November 11, 2026." It cites a 15 Jun 2026 circular on computing net worth (para 6(c)) and a 5 Nov 2026 circular on cyber resilience for non-bank payment system operators (para 9(e)).
- **Definitions:**
  - A PA aggregates payments from customers to merchants through one or more channels and settles the funds to the merchants (para 4(i)).
  - A Payment Gateway provides technology routing without handling funds and falls outside the Direction (paras 4(j) and 10(g)).
- **Authorisation:**
  - Banks need no authorisation (para 5(a)).
  - Non-banks must apply and must be Indian companies whose objects cover PA activity (paras 5(b)–(c)).
  - Net worth must be ₹15 crore at application and ₹25 crore by the end of the third financial year, and maintained after that (para 6).
  - Entities doing only PA-Physical business had to apply by 31 Dec 2025 or wind up by 28 Feb 2026 (para 5(d)).
- **Business limits:**
  - A PA may aggregate funds only for merchants it has a contract with (para 10(a)).
  - A PA may not run a marketplace business (para 10(b)).
  - A marketplace onboarded by a PA must not accept payments for sellers not onboarded to that marketplace (para 13(f)).
  - A PA may not set transaction-amount limits for a payment mode (para 10(d)).
- **Escrow (the successor to "nodal accounts"):**
  - Non-bank PAs must keep collections in an escrow account at a Scheduled Commercial Bank (para 16(a)). One additional escrow account at another SCB is allowed.
  - Permitted debits are limited to: payments to onboarded merchants, refunds, transfers to other PAs, the PA's commission, and payments to a third party on the merchant's direction. The third-party route is allowed only where the merchant's annual turnover exceeds ₹40 lakh (or exports exceed ₹5 lakh) and the third party is the payee for the underlying goods or services (Table 1).
  - The day-end balance must at least equal funds collected but not yet settled.
  - Escrow cannot be used for cash-on-delivery (para 18(b)).
- **Settlement timing:** the text as retrieved leaves merchant settlement timelines to the PA–merchant agreement and sets no fixed T+1. A search summary of news and law-firm coverage said settlement is "generally due within T+1." Candidate sources are [Outlook Business](https://www.outlookbusiness.com/news/rbi-issues-new-master-directions-for-payment-aggregators-rules-take-effect-immediately) and [Mondaq](https://www.mondaq.com/india/financial-services/1689480/an-analysis-of-the-reserve-bank-of-indias-master-direction-on-regulation-of-payment-aggregators-2025), but I did not confirm which one says it. Treat this as a conflict to check against the PDF.
- **Merchant KYC (para 13):**
  - Customer due diligence follows the KYC Master Direction, with retrieval from CKYCR (13(a)).
  - A simplified route applies to small merchants with turnover up to ₹40 lakh: PAN or Form 60, contact-point verification, and an OVD of the proprietor (13(b)).
  - Background checks are required (13(c)), and each merchant gets an MCC and Merchant ID (13(e)).
  - The PA must **validate that funds go only to the merchant's own bank account** (13(g)) and monitor merchant transactions on an ongoing basis (13(h)).
  - Non-bank PAs must register with FIU-IND (13(i)).
  - Merchants onboarded up to 31 Dec 2025 must be brought into compliance within one year. From 1 Jan 2026, all new onboarding must follow the Direction (13(j)).
- **Data and security:**
  - Card credentials must not be stored in any database the merchant can access (Annex 1, para 2.1).
  - Data must be stored on infrastructure that does not belong to external jurisdictions (Annex 1, para 1.16).
  - Payment-system data storage follows the 2018 circular (para 9(c)).
  - Annual system and cyber-security audits must be done by CERT-In-empanelled auditors (para 9(d)).
- **Disputes:**
  - PAs need a dispute framework with refund timelines that follows the 2019 rules on turnaround times for failed transactions (para 8(a)).
  - Refunds go back to the original payment method (para 10(f)).
  - Merchants' policies and a named grievance officer must be published (paras 8(c)–(d)).

**Credit cards for rent and maintenance**
- Within days of the 15 Sept 2025 Directions, PhonePe, Paytm and CRED stopped credit-card rent payments. PAs may now process payments only for contracted, KYC-verified merchants, and most landlords are not merchants. — [Business Standard, 18 Sept 2025](https://www.business-standard.com/finance/personal-finance/phonepe-paytm-cred-end-rent-service-as-rbi-tightens-payment-rules-125091800422_1.html); [Entrackr](https://entrackr.com/news/cred-phonepe-paytm-stop-rent-payments-via-credit-cards-10474094); [Free Press Journal](https://www.freepressjournal.in/business/rbis-new-rule-shakes-up-rent-payments-phonepe-paytm-to-shut-credit-card-option)
- Several of these apps had already paused rent-by-card in March 2024 and resumed only after tightening KYC — [Stocktwits/Asianet summary](https://stocktwits.com/news-articles/markets/equity/rbi-crackdown-ends-credit-card-rent-payments-on-fintech-apps/chDcqncR3Gq). This came from a search summary covering several articles, and I did not confirm that this article is the one that says it.
- Issuer fees on HDFC cards:
  - HDFC charges 1% on rental transactions (MCC 6513) made through third-party platforms such as CRED, Paytm, CheQ and MobiKwik ([HDFC Bank customer notice](https://v.hdfcbank.com/htdocs/common/sms-communication.html)).
  - The cap is reported inconsistently: ₹4,999 per transaction according to [Business Standard, Jun 2025](https://www.business-standard.com/finance/personal-finance/swiping-your-hdfc-card-for-rent-or-wallets-new-charges-kick-in-soon-125060300617_1.html), but per month according to [Paisabazaar](https://www.paisabazaar.com/credit-card/hdfc-credit-card-updates-2025/).
  - HDFC also charges 1% on education payments made through third-party apps (same sources).
- Other issuers:
  - Axis Bank charges 1% of the amount on rental transactions ([Axis Bank fee schedule, Privilege Easy card](https://www.axisbank.com/retail/cards/credit-card/privilege-easy-credit-card/fees-charges)). One search result said Yes Bank was moving to 1% plus GST on rent through third-party platforms, but I could not attribute that to a specific source.
  - SBI Card charges 1% on utility payments above ₹50,000 per billing cycle from 1 Dec 2024. ICICI and HDFC have similar ₹50,000 utility thresholds, per a user-generated thread that needs verification ([DesiDime](https://www.desidime.com/discussions/credit-card-utility-limits?post_id=11187214)).
  - From 1 Apr 2026, SBI Card stopped reward points on rent for several cards, and ICICI revised its card fees ([Paytm blog](https://paytm.com/blog/credit-card/credit-card-rule-changes-2024/)).

**Payment-data localisation**
- RBI circular DPSS.CO.OD.No 2785/06.08.005/2017-18 of 6 Apr 2018 requires payment-system data to be stored only in India. Per the RBI FAQ ([RBI FAQ on Storage of Payment System Data](https://www.rbi.org.in/Scripts/FAQView.aspx?Id=130)):
  - The data covered is end-to-end transaction data, including customer data such as name, mobile, email, Aadhaar and PAN, and payment credentials.
  - Processing abroad is allowed, but the data must be deleted abroad and brought back to India within one business day or 24 hours, whichever is earlier.

**E-mandates and UPI AutoPay.** All points below come from the [RBI e-mandate framework](https://rbi.org.in/Scripts/NotificationUser.aspx?Id=13374&Mode=0).
- RBI's "Digital Payments – E-mandate Framework, 2026" was issued on 21 Apr 2026 (RBI/DPSS/2026-27/396; RBI/CO.DPSS.POLC.No.S56/02.14.003/2026-27). It consolidates the earlier circulars and covers recurring payments on **cards, PPIs and UPI**.
- **AFA exemption:** recurring transactions up to **₹15,000** need no additional authentication. The limit is ₹1 lakh for insurance premiums, mutual-fund subscriptions and credit-card bill payments. Anything above the limit needs AFA on each debit.
- AFA is required at registration and for the first transaction, and also for any modification, withdrawal or opt-out.
- **Pre-debit notice:** at least **24 hours** before the debit, showing the merchant, amount, date and time, mandate reference and reason.
- Customers can opt out of a single debit or the whole mandate. The e-mandate facility must be free to customers.
- Mandates can be fixed or variable. Variable mandates are subject to an overall RBI cap and a maximum set by the customer.
- The framework adopts its authentication definitions from the RBI (Authentication mechanisms for digital payment transactions) Directions, 2025, dated 25 Sept 2025.

**BBPS (Bharat Connect)**
- Bharat Connect is the rebranded BBPS, operated by NPCI Bharat BillPay Ltd ([NPCI](https://www.npci.org.in/who-we-are/group-companies/npci-bharat-billpay-ltd/bharat-Connect-overview)).
- Its category list includes "Housing Society Maintenance," with about 370 billers in a cached listing ([Bharat Connect categories](https://www.bharat-connect.com/gu/categories/)).
- Banks list housing-society maintenance among bills payable through BBPS ([Axis Bank](https://axis.bank.in/business-banking/bharat-bill-payment-system)). Apps such as Bajaj Finserv and Paisabazaar list individual co-operative housing societies as billers ([Paisabazaar](https://www.paisabazaar.com/housing-society-bill-payment/); [Bajaj Finserv](https://www.bajajfinserv.in/housing-bill-payment)).

**MDR on UPI and RuPay**
- Zero MDR on UPI and RuPay debit cards has applied since Jan 2020. The Taxation and Other Laws (Amendment) Bill, 2026 amends s.10A of the Payment and Settlement Systems Act to allow MDR at large merchants. The Rajya Sabha passed it on 10 Aug 2026. — [Business Today, 4 Aug 2026](https://www.businesstoday.in/india/story/no-extra-charges-for-consumers-yet-govts-new-bill-opens-door-for-mdr-on-upi-and-rupay-transactions-at-large-merchants-547029-2026-08-04); [Business Today, 11 Aug 2026](https://businesstoday.in/latest/economy/story/heres-how-much-mdr-could-be-charged-on-upi-and-rupay-transactions-548523-2026-08-11)
- The Finance Minister's office called the change "enabling" and said it does not impose a charge on users ([Business Today, 22 Aug 2026](https://www.businesstoday.in/latest/economy/story/the-rs-606-problem-what-happens-when-india-puts-a-price-on-upi-550747-2026-08-22)).
- Reported framework from **15 Oct 2026** ([Inc42, 15 Sept 2026](https://inc42.com/?p=572596); [Al Jazeera, 17 Sept 2026](https://www.aljazeera.com/features/2026/9/17/india-to-impose-controversial-fee-for-upi-instant-payments-who-benefits)):
  - **0.4%** MDR on UPI P2M payments above ₹2,000, capped at **₹300** for payments of ₹75,000 and above.
  - A flat ₹5 per transaction for designated sectors: railways, telecom, insurance, fuel, and utilities such as electricity, water and piped gas.
  - 0.02%, capped at ₹300, for capital-market payments.
  - Payments of ₹2,000 or less and P2P transfers stay free.
  - Small merchants receiving up to ₹1 lakh a month through UPI QR into their own account stay at zero. A merchant that exceeds ₹1 lakh for three consecutive months moves to the P2M category.
  - Merchants may not pass the MDR on to customers.
- Conflicts:
  - Earlier reporting said rates of 0.3–0.5% were "still being settled" ([Business Today, 22 Aug 2026](https://www.businesstoday.in/latest/economy/story/the-rs-606-problem-what-happens-when-india-puts-a-price-on-upi-550747-2026-08-22)), and one report said the notification prescribed no rate ([Sunday Guardian](https://sundayguardianlive.com/news/govt-opens-door-to-upi-charges-on-high-value-payments-protects-96-of-transactions-285247/)).
  - Coverage disagrees on whether RuPay debit cards are included. The Department of Financial Services reportedly said they remain outside.
  - The Centre denied that US pressure drove the change ([Inc42](https://inc42.com/buzz/centre-rejects-external-pressure-claims-over-upi-mdr-rollout/)).

### Inferences

**Do not hold society funds.** A platform that collects maintenance into its own bank account and then pays societies fits the para 4(i) definition of a PA. Doing that without authorisation would breach the RBI regime, and probably the Payment and Settlement Systems Act requirement to be authorised; I did not retrieve that provision's text. Two routes are compliant:
- **Model A (recommended):** the platform acts as a technology service provider or payment-gateway layer.
  - Each society is onboarded by an authorised PA or bank as a merchant. Most societies collect more than ₹40 lakh a year, so expect full KYC: registration certificate, PAN, a bank account in the society's name, a committee resolution, and KYC of signatories.
  - Settlement goes from the PA's escrow to the society's own account, as para 13(g) requires.
  - The platform bills its own fees separately, either as a SaaS invoice to the society or as a convenience fee the platform collects as a merchant in its own right.
- **Model B:** the platform obtains its own PA authorisation. This means ₹15 crore net worth, escrow, FIU-IND registration, CERT-In-empanelled audits and the RBI cyber-resilience directions. It is only worth it at scale. Model B also prevents the platform from running a marketplace business, because PAs cannot (para 10(b)).

**Vendor payouts.** Paying a society's vendors, such as the security agency or housekeeping contractor, directly from PA escrow is possible only on the society's specific direction and only where the society's turnover exceeds ₹40 lakh. It is simpler to settle to the society and pay vendors from the society's bank account, using bank payout APIs or maker-checker approval in the accounting module.

**Marketplace features.** If the app sells home services or classifieds with payments, the platform is a "marketplace merchant." It must onboard every seller it collects for (para 13(f)) and must not be the PA itself.

**Credit-card acceptance.** Unlike rent paid to landlords, maintenance paid to a KYC-verified society merchant remains processable by card. Issuer fees can still apply depending on how the transaction is classified (MCC) and whether it runs through a "third-party app." Any convenience fee must be shown transparently. PAs cannot cap amounts by payment mode, but merchants may choose which modes to accept.

**MDR economics from 15 Oct 2026.** Most societies collect well over ₹1 lakh a month and will not count as "small merchants." UPI payments above ₹2,000 may therefore cost 0.4%, capped at ₹300, and the society cannot surcharge residents for it under the reported NPCI rule. The product needs to:
- model MDR per payment mode;
- decide whether to absorb it into SaaS pricing or into the society's budget heads;
- check whether "housing society maintenance" falls in the ₹5 "utilities" bucket. This is unknown.

**AutoPay design.**
- A monthly maintenance bill of ₹15,000 or less can be collected by UPI or card e-mandate without AFA on each debit. Quarterly bills above ₹15,000 need AFA each time.
- Build 24-hour pre-debit notices (the issuer or PSP sends them, but the platform should mirror them), variable-amount mandates with a resident-set maximum, and easy opt-out.

**BBPS listing.** Listing each society as a Bharat Connect biller under "Housing Society Maintenance" lets residents pay from any bank or UPI app using bill-fetch. The platform could partner with a Biller Operating Unit. Becoming a BOU itself would need RBI authorisation, which I did not verify.

**Data handling.**
- Never store card numbers; keep PA tokens and transaction references only.
- Keep payment data in India, which the RBI 2018 circular imposes contractually through the PA agreement.
- Reconcile PA settlement reports against bills. Show refund turnaround times in the app.

### Gaps
- No primary NPCI circular was retrieved for the UPI MDR. Unconfirmed: the final rate, the 15 Oct 2026 implementation, the treatment of RuPay debit cards, and whether housing-society maintenance falls into a designated-sector flat-fee category. The web-search budget was exhausted before I could check post-15-Oct coverage.
- Settlement T+1 versus "per agreement" under the 2025 PA Directions: the retrieved text and the news coverage differ.
- No source on how PAs classify housing-society maintenance by MCC (for example 6513 versus an association MCC). That classification drives issuer fees on card payments.
- The UPI AutoPay per-mandate ceilings set by NPCI and the effective date of RBI's Authentication Directions 2025 (believed to be 1 Apr 2026) were not verified.
- BBPS biller-onboarding rules for housing societies and the need for BOU authorisation were not verified.
- RBI KYC Master Direction document lists for societies, associations and trusts were not retrieved.

---

## 3. Tax: GST on RWA maintenance (₹7,500 and ₹20 lakh thresholds, ITC, rulings), TDS by societies (including the Income-tax Act 2025 renumbering), income tax and mutuality, and e-invoicing

### Takeaway
GST exempts an RWA's charges to members up to ₹7,500 per member (per flat) per month. CBIC's 2019 circular says that if the charge exceeds ₹7,500 the entire amount is taxable at 18%, and only RWAs with turnover above ₹20 lakh must register and pay. The Madras High Court held that only the excess is taxable, but that 2021 ruling is stayed and pending. Separately, the Kerala High Court struck down GST's "deemed supply" between associations and members (s.7(1)(aa)) in April 2025, and the Union's appeal is pending in the Supreme Court. The conservative and common practice is to charge GST on the whole amount and keep records for any refund. From 1 Apr 2026, the Income-tax Act 2025 renumbered TDS into s.393 without changing the main rates: contractors 1% or 2% (₹30,000 per payment or ₹1 lakh a year), professional fees 10% and technical fees 2% (₹50,000), rent 10% or 2% (₹50,000 a month). The billing and accounting modules must handle both GST and TDS.

### Cited Findings

**GST on maintenance**
- Legal basis: Entry 77 of Notification 12/2017-Central Tax (Rate), dated 28 Jun 2017, as amended by Notification 02/2018-CT(Rate) of 25 Jan 2018. It exempts services by an unincorporated or non-profit body to its own members, by way of reimbursement or contribution of **up to ₹7,500 per month per member**, for sourcing goods or services for common use in a housing society or residential complex. The limit was ₹5,000 before 2018. — [TaxGuru, 8 Jun 2026](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html)
- CBIC Circular 109/28/2019-GST of 22 Jul 2019 ([TaxGuru, 8 Jun 2026](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html)):
  - If charges exceed ₹7,500 a month, **the entire amount** is taxable at 18%. For example, all of ₹9,000 is taxed, not just the ₹1,500 excess.
  - The limit applies **per flat** for members who own several flats.
  - Registered RWAs can claim **ITC** on inputs such as security, housekeeping, lift maintenance and DG diesel, and on capital goods such as generators and pumps.
- Registration threshold: an RWA must register and pay GST only if its aggregate turnover exceeds **₹20 lakh**. Both conditions, above ₹7,500 and above ₹20 lakh, must be met. — [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html); [Business Today, 17 Apr 2025](https://www.businesstoday.in/personal-finance/tax/story/gst-on-apartment-maintenance-a-tax-firm-clears-the-air-on-rs7500-rule-confusion-472415-2025-04-17)
- Rate: 18% (9% CGST plus 9% SGST) where tax applies — [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html)
- **Electricity (Circular 206/18/2023-GST, 31 Oct 2023):** electricity supplied with maintenance is a composite supply. Electricity recovered as a pure agent at actual DISCOM rates, including individually sub-metered supply at cost, is excluded from value. Advance rulings in Haryana, Karnataka and West Bengal treat common-area electricity as taxable. — [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html)
- **Greenwood Owners Association v. Union of India (Madras HC):**
  - On 1 Jul 2021 a single judge held that only contributions above ₹7,500 are taxable. The judge quashed the AAR ruling and the circular to that extent. — [LiveLaw](https://www.livelaw.in/news-updates/madras-high-court-gst-only-on-amount-exceeding-7500-collected-by-rwas-177545)
  - A Division Bench stayed this on the Revenue's appeal (W.A. Nos. 2318 and 2321 of 2021). Sources give the stay date as 7 Oct 2021 or 9 Sept 2021. — [Bar & Bench](https://www.barandbench.com/news/litigation/madras-high-court-gst-exemption-for-rwa-contributions); [TaxGuru](https://taxguru.in/goods-and-service-tax/madras-hc-stays-gst-exemption-rwa-contributions.html)
  - The appeal was still pending as of Jun 2026 ([TaxGuru, 8 Jun 2026](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html)).
  - Conflict: [Business Today, Apr 2025](https://www.businesstoday.in/personal-finance/tax/story/gst-on-apartment-maintenance-a-tax-firm-clears-the-air-on-rs7500-rule-confusion-472415-2025-04-17) presents Greenwood as good law in Tamil Nadu and does not mention the stay.
- **Mutuality under GST: s.7(1)(aa).**
  - Section 108 of the Finance Act 2021 inserted s.7(1)(aa) into the CGST Act with retrospective effect. It deems supplies between a non-individual person and its members to be taxable. — [Legal500/Aurtus, 7 Jan 2026](https://www.legal500.com/intelligence/india/tax/doctrine-of-mutuality-%E2%80%93-the-never-ending-saga)
  - On 11 Apr 2025, a Kerala High Court Division Bench in IMA Kerala State Branch v. Union of India struck down s.2(17)(e), s.7(1)(aa) and its Explanation as beyond Articles 246A, 366(12A) and 265. — [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html); [EY](https://www.ey.com/en_in/technical/alerts-hub/2025/04/provisions-under-gst-deeming-transactions-between-association-and-its-members); [Onmanorama](https://onmanorama.com/news/kerala/2025/04/13/kerala-high-court-strikes-down-gst-on-club-supplies.html)
  - The Union's appeal is pending in the Supreme Court (SLP(C) Nos. 18349-18350/2025). A separate challenge is pending in the Punjab & Haryana High Court. Advisers recommend paying under protest and filing refund claims in time. — [Legal500/Aurtus](https://www.legal500.com/intelligence/india/tax/doctrine-of-mutuality-%E2%80%93-the-never-ending-saga)
  - An earlier 2024 Kerala High Court order allowed GST to be collected from IMA only from 1 Jan 2022, when the provision was notified ([Onmanorama, Jul 2024](https://www.onmanorama.com/news/kerala/2024/07/25/indian-medical-association-charitable-body-high-court-brings-doctors-club-gst.html)).

**TDS under the Income-tax Act 2025 (from 1 Apr 2026)**
- The new Act applies to payments or credits made on or after 1 Apr 2026, and s.393 consolidates resident non-salary TDS. Earlier transactions remain under the 1961 Act. — [India Briefing](https://india-briefing.com/news/section-393-income-tax-act-2025-tds-rules-rates-compliance-guide-44450.html/); [Business Today, 16 Apr 2026](https://www.businesstoday.in/personal-finance/tax/story/bt-explainer-tds-tcs-shake-up-decoding-new-tax-rates-codes-and-compliance-rules-525983-2026-04-16)
- Mapping for tax year 2026-27 ([TaxGuru TDS chart](https://taxguru.in/income-tax/income-tax-act-2025-tds-rates-thresholds-compliance-ty-2026-27.html)):

| Payment | Old section | New reference | Payment code | Rate | Threshold |
|---|---|---|---|---|---|
| Contractors, individual/HUF payee | 194C | 393(1)[6(i)] | 1023 | 1% | ₹30,000 per payment / ₹1 lakh aggregate |
| Contractors, other payees | 194C | 393(1)[6(i)] | 1024 | 2% | ₹30,000 per payment / ₹1 lakh aggregate |
| Fees for technical services | 194J(a) | 393(1)[6(iii)] | 1026 | 2% | ₹50,000 |
| Professional fees | 194J(b) | 393(1)[6(iii)] | 1027 | 10% | ₹50,000 |
| Rent of plant and machinery | 194I(a) | 393(1)[2(ii)] | 1008 | 2% | ₹50,000 per month |
| Rent of land, building or furniture | 194I(b) | 393(1)[2(ii)] | 1009 | 10% | ₹50,000 per month |
| Commission or brokerage | 194H | 393(1)[1(ii)] | 1006 | 2% | ₹20,000 |

- The Act mainly restructures section numbers, forms and payment codes, and "most" rates and thresholds are unchanged ([TaxGuru](https://taxguru.in/income-tax/income-tax-act-2025-tds-rates-thresholds-compliance-ty-2026-27.html)).
- A reader comment on that page mentions new return form numbers such as "Form 140" replacing 26Q. This is unverified.

### Inferences
- **The billing engine needs a GST rules layer**, working out tax per flat per month:
  - Exclude pure-agent items (actual-cost electricity and water, municipal taxes passed through) from the ₹7,500 test, following Circular 206 on electricity. Treating property tax as a pass-through is an industry practice I did not verify.
  - Convert quarterly or annual bills to a monthly equivalent. Applying the per-month test to ₹22,500 a quarter is my inference.
  - If the monthly amount exceeds ₹7,500, tax the full amount at 18% (the CBIC default). Offer an "excess-only" option only behind a legal-advice warning, since Greenwood is stayed.
  - Turn GST on only when the society is registered or crosses ₹20 lakh. Track ITC on vendor bills. Issue tax invoices or bills of supply. Keep refund-ready records in case the Kerala or Madras rulings are upheld.
- **The accounting module needs TDS workflows:**
  - Capture vendor PAN, payee type and service type, and map each to the s.393 table entry and payment code, keeping the 1961-Act section labels for FY 2025-26 history.
  - Track thresholds per payee per tax year, raise challans and quarterly returns, and issue TDS certificates.
  - Societies (co-operative societies, SRA-registered societies, associations) are generally "persons responsible" for TDS on contractor and professional payments. This rests on the 1961 Act's s.194C payer list and s.194J; I did not re-verify the equivalent wording in the 2025 Act.
  - When a society pays the platform's own SaaS fee, the society may deduct TDS, likely under the professional or technical-fees entry. The platform should support uploading TDS certificates and reconciling against Form 26AS or its new equivalent.
- The platform's own SaaS and convenience fees are taxable supplies at 18% GST. This is a general GST principle; I did not check it for this note.
- If the platform collects payments for societies' supplies, check whether it is an "electronic commerce operator" required to collect TCS under CGST s.52. This is a risk flag only, as no source was found.

### Gaps
- **Income-tax mutuality for housing societies** was not verified because the search budget ran out. Believed position: under the mutuality principle, members' contributions to a housing society or RWA are not taxable (CIT v. Bankipur Club, SC 1997, and Bombay HC rulings on transfer fees such as Sind Co-op HSG and Mittal Court Premises). Interest earned from banks and receipts from non-members (mobile-tower rent, hoardings, hall hire to outsiders) are taxable. Co-operative societies may claim the s.80P equivalent for certain incomes. All of this is UNVERIFIED, including the equivalent sections in the 2025 Act.
- **E-invoicing:** I could not retrieve the CBIC notification. Believed position: e-invoicing is mandatory for registered persons whose aggregate turnover in any year since 2017-18 exceeds ₹5 crore, effective 1 Aug 2023. Large townships could cross this. UNVERIFIED.
- GST treatment of sinking or repair funds, transfer premium, non-occupancy charges, late-payment interest and parking charges was not retrieved.
- Whether the 56th GST Council's 2025 rate changes touched RWA services was not checked. No source suggested a change to the ₹7,500 limit.
- New TDS return and certificate form numbers and due dates under the Income-tax Rules 2026 are UNVERIFIED.

---

## 4. Society and association law: Maharashtra MCS Act and its housing chapter, 2026 Rules and model bye-laws, apartment-ownership laws in other states, RWAs under the Societies Registration Act, RERA handover, and online or hybrid AGMs and e-voting

### Takeaway
Maharashtra has not passed a separate housing-society act. In January 2026 it set up a high-level committee to review the 1960 Act. On 18 Jun 2026 it notified the MCS (Amendment) Rules, 2026, which add a housing-society chapter (Chapter XI-B, Rules 106C-1 to 106C-14) to the 1961 Rules. That chapter is effectively the product specification for Maharashtra billing and governance:
- fund minimums;
- the permitted heads of charge and how each is shared;
- interest on arrears capped at 12% simple a year;
- non-occupancy charges capped at 10% of service charges;
- quorum, notice and video-conference participation in general meetings;
- recorded redevelopment meetings;
- nomination and recovery forms (Y-series).

A Dec 2025 Bill, whose enactment is unconfirmed, would add document-inspection rights and virtual or hybrid AGMs to the Act. Revised Model Bye-Laws were in draft in Aug 2026. I could not verify, within the search budget, the rules for other states, RWAs under the Societies Registration Act, or RERA's handover provisions.

### Cited Findings

**Maharashtra Co-operative Societies (Amendment) Rules, 2026**
- Notified on 18 Jun 2026 by the Co-operation, Marketing and Textiles Department. They insert Chapter XI-B (Rules 106C-1 to 106C-14) into the MCS Rules, 1961, delete Rules 20A and 20B, and delete Forms J-1, J-2 and M-1 to M-19. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html); [Trilegal, 12 Aug 2026](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/)
  - Trilegal does not state a separate commencement date, so the in-force date is UNVERIFIED.
- **Registration:** name reservation and permission to open a bank account on Form Y-1, which the Registrar must decide within 30 days. Electronic filing is allowed. Fees are ₹5,000 for tenant-ownership housing societies. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Membership:**
  - Ordinary members need at least 5 shares, a ₹500 entrance fee and a registered instrument. Associate members apply on Form Y-5A.
  - Nomination is on Form Y-4 with an indemnity bond. Nominee details go in the Rule 32 register.
  - Provisional membership for legal heirs requires notices in 2 local dailies and on the notice board. Family arrangements use Form Y-5.
  - Source: [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Funds:** sinking fund at least **0.25% a year** of the architect-certified construction cost per flat; repair and maintenance fund at least **0.75% a year**; a major repair fund by area; a mandatory election fund; an education fund of ₹10 per member per month. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html); see also [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/)
- **Heads of charge (Rule 106C-12):** service charges, property tax, water, lift, parking, interest on default, loan instalments, non-occupancy charges, insurance, lease rent and NA tax. Each is apportioned differently:
  - service charges: equally per flat;
  - property tax: at the local-authority rate, with the common-area share by carpet area;
  - water: by number and size of taps;
  - lift: equally among flats in buildings with a lift;
  - insurance and lease rent: by carpet area;
  - parking: at the rate set by the general body;
  - **interest on default: capped at 12% simple a year**;
  - **non-occupancy charges: 10% of service charges**.
  - Source: [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Spending and borrowing limits:** the committee may make one repair spend per year without general-body approval, from ₹1 lakh (up to 25 members) to ₹5 lakh (more than 1,000 members). Borrowing is limited to 10 times net funds. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Meetings (Rule 106C-13):**
  - The AGM is held under s.75.
  - Quorum is two-thirds of members or 20, whichever is less. A meeting without quorum is adjourned by 7–30 days.
  - Decisions need 51% of those present, **including members attending by video**.
  - SGMs need 5 clear days' notice.
  - **Participation by video-conference or other audio-visual means is permitted.** The system must record and recognise participation and store the proceedings with date and time.
  - E-voting is not mentioned.
  - Source: [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Redevelopment meetings:** 14 clear days' notice, a quorum of two-thirds, a Registrar's representative present, **mandatory video recording**, and approval by 51% of total members to choose a developer. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html); [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/)
- **Registers:** a standardised register of members (Rule 33, Form J) and the nomination register (Rule 32) — [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/); [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)
- **Recovery of dues under s.154B-29 (Rule 106C-14):**
  - Application on Form Y-6 with a ₹100 court fee, a certified dues account, certified resolutions on charges and interest, and the society's notice.
  - Notice to the defaulter within 15 days.
  - The target is a decision within 3 months of the first hearing, ending in a Form Y-7 recovery certificate.
  - Source: [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html); [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/)
- **Model bye-laws:** every co-operative housing society must adopt the approved model bye-laws within a prescribed period (Rule 106C-13) ([Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/)). Draft revised Model Bye-Laws were published with objections due by 27 Aug 2026. These are PROPOSED. — [Puranik & Associates, 1 Jul 2026](https://puranikassociates.com/blog/mcs-act-2025-amendments-maharashtra-chs)

**Maharashtra Act-level changes (enactment status UNVERIFIED)**
- The Maharashtra Co-operative Societies (Amendment) Bill, 2025, issued on 12 Dec 2025, reportedly would:
  - let members inspect all documents, records and audio-visual material free of charge under s.154B-8(1), except personal information protected by privacy law;
  - legalise virtual and hybrid general meetings, with video recording and attendance capture;
  - cap penal interest at 12%.
  - Source: [Puranik & Associates](https://puranikassociates.com/blog/mcs-act-2025-amendments-maharashtra-chs)
- A Government Resolution of 2 Jan 2026 set up a high-level committee to review the 1960 Act and 1961 Rules, focusing on elections and housing-society governance. No standalone housing-society act has been passed. — [Squarefeat India](https://squarefeatindia.substack.com/p/big-changes-ahead-for-housing-societies); see also [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/), which describes the 2026 Rules as a "dedicated statutory framework" inside the existing Rules.

**RERA**
- RERA came into force on 1 May 2016 for 61 of its 92 sections, and the remaining provisions on 1 May 2017 ([Wikipedia: RERA](https://en.wikipedia.org/wiki/Real_Estate_(Regulation_and_Development)_Act,_2016)). I did not retrieve the text of the sections that deal with associations (see Gaps).

### Inferences
- **Configurable "jurisdiction rule packs."** Maharashtra should be the first, fully specified pack:
  - fund accruals at 0.25% and 0.75% of construction cost, plus the ₹10 education fund;
  - apportionment per head of charge (per flat, carpet area, taps, lift flats);
  - non-occupancy charges capped at 10% of service charges, with logic to flag let-out flats;
  - simple interest on arrears capped at 12% a year;
  - Form J and nomination registers;
  - Y-4, Y-5 and Y-5A workflows;
  - an export pack for Form Y-6 recovery applications (certified ledger, resolutions, notices);
  - committee spending caps enforced through approval workflows;
  - meeting tooling: notices with clear-day counting, quorum including video attendees, attendance capture, recording and timestamped storage, and resolution tallies at 51% of those present;
  - for redevelopment, 51% of total members, video recording, and a copy for the Registrar.
- **e-voting is not expressly authorised** in the 2026 Rules as reported. Ship "in-meeting voting by attendees present physically or by video" rather than remote ballots, unless the bye-laws or the pending Act amendment allow more.
- **Document inspection (if the 2025 Bill is enacted):** a member self-service "records room" with privacy redaction lines up with DPDP.
- **Other states:** build a generic configuration (fund heads, interest caps, meeting rules) and populate it per state after legal review.

### Gaps
I could not verify the following within the search budget, so none is stated as fact:
- **Date and contents of Chapter XIII-B of the MCS Act**, the housing-society chapter believed to have been inserted by the Maharashtra Co-operative Societies (Amendment) Act 2019, effective around March 2019 (ss.154B-1 to 154B-31). Its existence is indirectly confirmed by references to s.154B-29 (recovery) and s.154B-8 (inspection) above.
- The other matters asked about under the Maharashtra regime: elections, audit deadlines, annual returns to the Registrar, flat transfer/NOC rules, and the transfer-premium cap. I did not retrieve sources on these.
- **Apartment-ownership statutes elsewhere:** Karnataka Apartment Ownership Act 1972; Delhi Apartment Ownership Act 1986; Tamil Nadu Apartment Ownership Act 2022, believed to make associations mandatory; Telangana/AP Apartments (Promotion of Construction and Ownership) Act 1987; Haryana Apartment Ownership Act 1983; West Bengal Apartment Ownership Act 1972; Kerala Apartment Ownership Act 1983; UP Apartment Act 2010; Gujarat Ownership Flats Act 1973. No 2024–26 amendments were checked.
- **RWAs under the Societies Registration Act 1860:** annual filing of the governing-body list with the Registrar (s.4), and state variants. Not verified.
- **RERA text:** believed to cover the promoter's duty to enable formation of an allottees' association within 3 months of a majority booking (s.11(4)(e)); conveyance and handover of common areas and documents to the association (s.17); essential services at reasonable charges until handover (s.11(4)(d)); 5-year structural-defect liability (s.14(3)); and allottees' duty to participate in forming the association (s.19(9)). All are UNVERIFIED, since the Act text could not be fetched (MoHUA and India Code returned 403).
- **Online or hybrid AGMs and e-voting outside Maharashtra**, for example under state Societies Acts, apartment acts or bye-laws. Not researched.

---

## 5. Security and identity: Aadhaar restrictions (masking, offline verification), police verification of tenants and domestic workers, CERT-In Directions 2022, and IT Act s.43A and the SPDI Rules

### Takeaway
UIDAI now runs a registration-based framework for "Offline Verification Seeking Entities" (OVSEs), live since early 2026 with about 300 entities onboarded. Its FAQ says offline verification **cannot be performed on behalf of another entity**. So a platform cannot offer Aadhaar verification to societies as a service under its own registration, and full Aadhaar copies or numbers should not be collected. A UIDAI rule banning private entities from storing Aadhaar photocopies was announced in Dec 2025, but no final notification was found.

Tenant and domestic-help verification comes from city police orders under s.163 BNSS (formerly s.144 CrPC). Breaching an order is punishable under s.223 BNS.

The CERT-In Directions of 28 Apr 2022 bind the platform as a body corporate or service provider:
- report specified incidents within 6 hours;
- keep logs for 180 days in India;
- sync clocks to NIC or NPL NTP;
- designate a point of contact.

IT Act s.43A and the SPDI Rules still apply until DPDP's main provisions start on 13 May 2027.

### Cited Findings

**Aadhaar**
- UIDAI's OVSE framework lets entities verify an Aadhaar holder offline without connecting to UIDAI's central database. It operates under the Aadhaar (Authentication and Offline Verification) Regulations, 2021 "as amended in 2025." Entities apply through ovse.uidai.gov.in, and UIDAI "may register" them after verification. — [UIDAI OVSE page](https://uidai.gov.in/en/ovse) (published 13 May 2026, updated Nov 2026)
- UIDAI's OVSE FAQ ([UIDAI OVSE FAQ](https://www.uidai.gov.in/ovse-faq), published 3 Jun 2026, updated 16 Sept 2026):
  - "Offline verification cannot be performed on behalf of another entity."
  - A registered OVSE may store verifiable credentials shared with the holder's explicit consent.
  - The Aadhaar Verifiable Credential carries only the **last 4 digits**, name, address, gender, date of birth and photograph.
  - Sharing with another entity needs written disclosure of each recipient and purpose, granular consent, and end-to-end deletion with acknowledgement if consent is revoked.
  - The FAQ cites s.8A(3) of the Aadhaar Act.
- About 100 entities had onboarded as OVSEs within about three months of the rollout ([UIDAI/PIB note](https://uidai.gov.in/images/100_Entities_Onboard_to_use_Aadhaar-Based_Offline_Verification.pdf)), and later reporting puts the figure at 300 ([Swarajya](https://swarajyamag.com/tech/from-hotels-to-hospitals-uidai-brings-300-entities-into-aadhaars-paperless-verification-system-app-nears-75-crore-downloads)).
- In Dec 2025, UIDAI's CEO said a rule had been approved requiring any private entity that verifies Aadhaar to register first. He also said UIDAI would soon forbid hotels, event organisers and others from collecting and storing Aadhaar photocopies, with verification instead by QR code, API or the new Aadhaar app with selective disclosure. — [BiometricUpdate, 9 Dec 2025](https://www.biometricupdate.com/202512/india-to-ban-aadhaar-photocopying-as-uidai-moves-to-regulate-private-sector-verification); [Business Standard, Dec 2025](https://www.business-standard.com/india-news/uidai-to-mandate-registration-for-entities-using-aadhaar-verification-125120700522_1.html)
  - A notification or effective date for the photocopy ban was not found.
  - The 2025 "Good Governance" amendment rules had already widened Aadhaar authentication to private entities for specified purposes ([BiometricUpdate](https://www.biometricupdate.com/202512/india-to-ban-aadhaar-photocopying-as-uidai-moves-to-regulate-private-sector-verification)).

**Police verification of tenants and domestic help**
- The duty comes from local orders issued by police commissioners or district magistrates under **s.163 BNSS** (formerly s.144 CrPC), not from a national statute. Guides report such orders in Delhi, Mumbai, Pune, Bengaluru and Hyderabad, among others. — [Housing.com](https://housing.com/news/is-police-verification-of-tenants-legally-necessary); [NoBroker, Mumbai](https://www.nobroker.in/blog/tenant-police-verification-in-mumbai/); [Kotak](https://www.kotak.bank.in/en/stories-in-focus/loans/home-loan/police-verification-for-tenants.html)
- Breaching such an order is punishable under **s.223 BNS** (formerly IPC 188), with up to six months' simple imprisonment, a fine of up to ₹2,500, or both, as reported in guides. Some pages still cite IPC 188. — [Outlook Money](https://www.outlookmoney.com/amp/story/invest/how-rwas-and-police-crackdowns-are-changing-urban-renting); [Housing.com](https://housing.com/news/is-police-verification-of-tenants-legally-necessary)
- Enforcement examples:
  - Pune police acted against 41 landlords and tenants under s.223 BNS in a single drive ([Outlook Money](https://www.outlookmoney.com/amp/story/invest/how-rwas-and-police-crackdowns-are-changing-urban-renting)).
  - Mira-Bhayandar Vasai-Virar (MBVV) police guidelines threaten FIRs for keeping tenants without verification ([Free Press Journal](https://www.freepressjournal.in/mumbai/fresh-guidelines-by-mbvv-kept-tenant-sans-police-verification-get-ready-to-face-fir-2)).
  - A Jammu DM's s.163 order requires owners and businesses to report tenants, **domestic helpers** and employees within 7 days ([Millennium Post via Magzter](https://www.magzter.com/tr/stories/newspaper/Millennium-Post-Delhi/JAMMU-DM-ORDERS-MANDATORY-TENANT-EMPLOYEE-VERIFICATION)).
- Delhi Police offers online tenant and servant registration ([Digit](https://www.godigit.com/property-insurance/home-insurance/tenant-verification/tenant-verification-in-delhi)). In Mumbai, offline verification starts at the local police station ([Housing.com](https://housing.com/news/mumbai-police-verification-importance-online-and-offline-procedure-and-other-details)).

**CERT-In Directions (No. 20(3)/2022-CERT-In, 28 Apr 2022, issued under IT Act s.70B(6))**
All points come from the [CERT-In Directions text](https://www.cert-in.org.in/PDF/CERT-In_Directions_70B_28.04.2022.pdf).
- **Who is covered:** service providers, intermediaries, data centres, body corporates and government organisations.
- **Time sync:** must connect to NIC or NPL NTP servers, or servers traceable to them. Multi-geography setups may use another accurate source that does not deviate from NPL or NIC.
- **Incident reporting:** must **report the incidents listed in Annexure I to CERT-In within 6 hours** of noticing them or being told of them, by email, phone or fax.
- **Point of contact:** must designate a PoC to interface with CERT-In, notified in the Annexure II format.
- **Logs:** must **enable logs of all ICT systems and keep them securely for a rolling 180 days within Indian jurisdiction**, and give them to CERT-In on request.
- **Reportable incidents (Annexure I)** include unauthorised access to IT systems or data, **data breach** and **data leak**, ransomware and other malware, identity theft and phishing, DoS and DDoS, **attacks on IoT devices**, **attacks affecting digital payment systems**, **attacks through malicious mobile apps** and **fake mobile apps**, unauthorised access to social-media accounts, and attacks on cloud systems.
- **Effective date:** 60 days after issue, i.e. late June 2022.
- **Penalty:** non-compliance can attract action under s.70B(7).
- **CERT-In FAQs (May 2022):** the reporting duty is statutory and overrides contractual confidentiality ([Nishith Desai Associates](https://nishithdesai.com/research-and-articles/hotline/technology-law-analysis/cert-in-releases-faqs-explaining-the-direction-on-cybersecurity-6139)).
  - Commentators disagree on log location. One reads FAQ 35 as letting logs sit abroad if they can be produced in reasonable time. Another points to FAQ 36, which says logs of foreign service providers must be stored in India.
  - Candidate sources: [Mondaq](https://www.mondaq.com/india/it-and-internet/1270332/6-hours-to-report-cyber-incidents-to-cert-in); [JSA FAQ note](https://jsalaw.com/wp-content/uploads/2022/09/JSA-Prism-Regulatory-Communications-FAQs-May-20220549.pdf). These came from a search summary and I did not check which source says which.
  - The safe reading is to keep logs in India, which is what direction (iv) itself says.
- **Related RBI requirement:** RBI's PA Directions require annual system and cyber audits by CERT-In-empanelled auditors, and RBI issued a 5 Nov 2026 cyber-resilience circular for non-bank PSOs. This matters only if the platform becomes a PA. — [RBI PA Master Direction](https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12896)

**IT Act s.43A and the SPDI Rules**
- The DPDP Act's remaining provisions start on 13 May 2027 ([Wikipedia: DPDP Act](https://en.wikipedia.org/wiki/Digital_Personal_Data_Protection_Act,_2023)). The amendment believed to omit IT Act s.43A is therefore not yet in force, and the s.43A and SPDI Rules 2011 regime continues for now. See Gaps.

### Inferences
- **Aadhaar handling for domestic help, tenants and staff:**
  - Do not capture full Aadhaar numbers or images. Accept masked Aadhaar or the last 4 digits only, or use DigiLocker-based or other OVSE flows.
  - Because UIDAI bars offline verification "on behalf of another entity," the platform cannot run verification for societies under its own OVSE registration. Either each society or agency registers as an OVSE, or the platform verifies only for its own purposes, for example its own staff and guard workforce if it employs them.
  - Remove any existing stores of Aadhaar photocopies before the ban is notified.
- **Police verification module:**
  - A city-aware checklist and reminders for tenants and domestic help.
  - Upload of the police acknowledgment or verification certificate.
  - A flag on tenants who move in without verification.
  - Deep links to city police portals such as Delhi's.
  - Do not file with police on a resident's behalf unless the resident has authorised it.
  - Restricted-access storage, because DPDP applies.
- **CERT-In compliance for the platform:**
  - NTP sync for all servers and IoT gate devices (boom barriers, ANPR cameras, guard tablets).
  - 180-day centralised log retention hosted in India.
  - A 24/7 incident desk that can report within 6 hours.
  - A registered point of contact.
  - The scope of reportable incidents (fake or malicious apps, IoT attacks, payment-system attacks) maps directly onto a society platform's attack surface.
  - The 180-day CERT-In log rule sits alongside the DPDP one-year log floor (Section 1). Set retention to at least 1 year, with logs stored in India.
- **SPDI baseline until May 2027:** passwords, bank, card and payment details, and any biometrics such as face templates are "sensitive personal data or information." That calls for a privacy policy, consent, reasonable security practices (ISO 27001 is the classic safe harbour), and a grievance officer. These are drawn from the SPDI Rules 2011 but were not re-verified in this session.

### Gaps
- Whether any UIDAI regulation amendment notifying the photocopy ban or mandatory registration has been gazetted, and its date.
- Whether housing societies are permitted users under the Good Governance (Aadhaar authentication) amendment rules.
- Current city-specific s.163 BNSS orders for Mumbai, Delhi, Bengaluru, Hyderabad, Chennai, Gurugram and Noida, including whether domestic-help registration is mandatory in each and how long the orders run. Most sources found were broker or real-estate blogs.
- The police-verification findings (the s.223 BNS penalty, the Pune drive against 41 people, the Delhi portal, the list of cities) came from one search summary. I could not open the Housing.com page (HTTP 406). The links to Outlook Money, Housing.com, Digit and NoBroker are the most likely sources, but I did not confirm them claim by claim.
- **Maharashtra leave-and-licence registration** under s.55 of the Maharashtra Rent Control Act 1999 was not verified.
- **SPDI Rules 2011 text**, and confirmation that s.44(2) of the DPDP Act (omitting s.43A) starts on 13 May 2027, were not retrieved.
- Any CERT-In amendments after 2022 (for example its 2025 audit-policy guidelines) were not checked.
- **IT (Intermediary Guidelines) Rules 2021** obligations for community posts and classifieds (grievance officer, takedown timelines, 2025 amendments) and **TRAI DLT/TCCCPR** rules for SMS notices were not researched. Both are relevant to the community-communication features.

---

## 6. Other recurring compliance a society faces that software could track: fire NOC, lift licences/AMC, STP norms, EV-charging rules (feature inputs)

### Takeaway
I found sourced detail only for Maharashtra EV-charging rules: a society must issue an NOC within 7 days of a compliant application, and building regulations require at least 20% EV-capable parking. The Maharashtra 2026 Rules also list lift, insurance, water, property-tax and parking heads, which feed a compliance and expense calendar. I could not verify fire-NOC, lift-licence and STP rules within the search budget. They should still be modelled as configurable recurring obligations.

### Cited Findings
- **EV charging (Maharashtra):** a government circular requires a society to issue an NOC within **seven days** of a compliant application, and it may refuse only for non-compliance with CEI guidelines. Building regulations separately require at least **20% of parking spaces** to be able to take EV chargers. — [Puranik & Associates, 1 Jul 2026](https://puranikassociates.com/blog/mcs-act-2025-amendments-maharashtra-chs)
  - The underlying circular number and date were not given.
- **Surplus funds (Maharashtra):** societies may reportedly invest surplus funds beyond bank FDs, in SEBI-regulated debt mutual funds, ETFs, corporate debt rated AA or above, and large-cap equity, with a general-body resolution. The legal source and status are unclear. — [Puranik & Associates](https://puranikassociates.com/blog/mcs-act-2025-amendments-maharashtra-chs)
- **Statutory heads of charge (Maharashtra):** lift costs, insurance, water, property tax, NA tax, lease rent and audit fees (internal, statutory, re-audit and test-audit) are recognised heads under Rule 106C-12. These are recurring items a compliance calendar can track. — [TaxGuru](https://taxguru.in/corporate-law/maharashtra-overhauls-co-operative-housing-society-rules.html)

### Inferences

**Feature: "Society Compliance Calendar"** with configurable obligations, owners, document vault, reminders and evidence upload:
- fire-safety certificates (Maharashtra Form B twice a year; NOC renewals in other states);
- lift licence and inspection renewals, and AMC expiry;
- STP consent to operate and lab reports (state pollution-board conditions for larger projects);
- insurance renewals;
- property-tax due dates;
- audit appointment and completion, AGM deadlines, and annual-return filing;
- GST and TDS returns (Section 3);
- DPDP and CERT-In incident drills (Sections 1 and 5);
- EV charger NOC requests with a 7-day SLA timer (Maharashtra);
- police-verification expiries (Section 5).

**Consolidated date calendar** (drawn from the sourced findings above):

| Date | Event | Source |
|---|---|---|
| 6 Apr 2018 | RBI payment-data localisation circular | [RBI FAQ](https://www.rbi.org.in/Scripts/FAQView.aspx?Id=130) |
| Late Jun 2022 | CERT-In Directions take effect (60 days after 28 Apr 2022) | [CERT-In](https://www.cert-in.org.in/PDF/CERT-In_Directions_70B_28.04.2022.pdf) |
| 31 Oct 2023 | GST Circular 206 on electricity in maintenance | [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html) |
| 11 Apr 2025 | Kerala HC strikes down CGST s.7(1)(aa); SC appeal pending | [TaxGuru](https://taxguru.in/goods-and-service-tax/gst-rwa-maintenance-charges-residents.html); [Legal500](https://www.legal500.com/intelligence/india/tax/doctrine-of-mutuality-%E2%80%93-the-never-ending-saga) |
| 15 Sept 2025 | RBI PA Directions 2025 issued (later updated to 11 Nov 2026) | [RBI](https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12896) |
| 13–14 Nov 2025 | DPDP Rules notified; Board provisions in force | [ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/); [PIB](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf) |
| 1 Jan 2026 | New PA merchant onboarding must follow the 2025 Directions | [RBI](https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12896) |
| 1 Apr 2026 | Income-tax Act 2025 in force; TDS under s.393 | [India Briefing](https://india-briefing.com/news/section-393-income-tax-act-2025-tds-rules-rates-compliance-guide-44450.html/) |
| 21 Apr 2026 | RBI e-mandate framework 2026 | [RBI](https://rbi.org.in/Scripts/NotificationUser.aspx?Id=13374&Mode=0) |
| 18 Jun 2026 | Maharashtra MCS (Amendment) Rules 2026 notified | [Trilegal](https://trilegal.com/knowledge-repository/update/redevelopment-reform-and-the-next-phase-of-co-operative-housing-governance-in-maharashtra/) |
| 15 Oct 2026 | Reported start of UPI MDR for large merchants (UNCONFIRMED) | [Inc42](https://inc42.com/?p=572596) |
| 13 Nov 2026 | DPDP consent-manager provisions in force | [ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/) |
| 13 May 2027 | DPDP core obligations, penalties, s.16 and Rule 15 in force (unless compressed) | [ConsentOS](https://consentos.in/learn/dpdp-rules-notification-status/) |

### Gaps
- **Maharashtra Fire Prevention and Life Safety Measures Act 2006:** believed to require owners or occupiers to file a Form B fire-safety certificate from a licensed agency every January and July. UNVERIFIED.
- **Lift laws:** for example, the Maharashtra Lifts, Escalators and Moving Walks Act 2017 and the Karnataka Lifts Act and Rules. Licence and annual-inspection cycles were not verified.
- **STP norms:** pollution-board consent-to-operate rules and environmental-clearance thresholds for large housing projects. Not verified.
- **EV:** the national Ministry of Power EV-charging guidelines (2024), the MoHUA Model Building Bye-laws EV amendment, and the Maharashtra EV Policy 2025 text. Not retrieved.
- The underlying circular for the Maharashtra 7-day EV NOC rule was not identified.
