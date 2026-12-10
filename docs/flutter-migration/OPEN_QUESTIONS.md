# Open Questions, Assumptions and Limitations

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`.
>
> Each question states **why it matters** and the **default we will assume** if no answer comes,
> so that silence does not block the work.

## 1. Decisions that block Phase 1

| # | Question | Why it matters | Default if unanswered |
|---|---|---|---|
| Q1 | **Do you approve the architecture** in `FLUTTER_ARCHITECTURE.md` (schema-driven engine, thin clean architecture, Cubit, Dio, go_router, get_it, run-time catalog)? | Gate for any implementation | — (no default: work stops here) |
| Q2 | **What is v1?** Proposed: Phases 1–3 (sign-in, home, notifications + push, approvals, my tasks, attendance, leave, expenses, timesheets, payslips, design/video requests). Alternative: Phases 1–2 only. | Scope, timeline, which roles to test with | Phases 1–3 |
| Q3 | **Who is the first audience?** All staff, or developers / designers / account managers first? | Home screen priorities, pilot group | All staff; pilot with developers, QA and designers |
| Q4 | **Test accounts and environment.** Is there a staging server? Can we get one account per role (developer, QA, PM, designer, motion, account manager, sales, sales manager, CEO, Super Admin)? | Nothing behind sign-in could be verified in Phase 0; integration testing is impossible without them | Request seeded accounts on a staging copy; never test with real passwords on production |
| Q5 | **Final app identity:** application id / bundle id (now `com.example.findogroup_erp_mobile`), display name (Arabic and English), store accounts. | Firebase, signing, store listing | `com.findogroup.erp`, "FindoGroup ERP" — to be confirmed |
| Q6 | **Brand assets:** is there a vector logo, a logo for dark backgrounds, an app icon, brand guidelines? The repo has only two PNGs (485×129 and 128×128) and an empty favicon. | App icon, splash, notification icon | Derive from the existing PNGs for the pilot only |
| Q7 | **Can the backend be changed** for this project, and by whom? | G1 (leave balance), G2 (net pay), D1/D2 (stale stage thresholds) in `MOBILE_API_REQUIREMENTS.md` | Yes, by the ERP team, additive only |

## 2. Product decisions

| # | Question | Why it matters | Default |
|---|---|---|---|
| Q8 | Should the app follow the web's **glass/blur look** exactly, or a lighter interpretation for performance on low-end Android? | Blur is expensive; identity vs. smoothness | Same colours, type and shapes; blur limited to a few surfaces with solid fallbacks |
| Q9 | **App lock** (biometric / PIN on resume) — required, optional per user, or none? | Payslips and client data on personal phones | Optional per user, off by default |
| Q10 | **Screenshot protection** on payslips? | Privacy | On for payslip screens |
| Q11 | **Offline:** is read-only access to already loaded data enough for v1? Are offline drafts wanted? | Cache design | Read-only cache + local drafts; no offline submission |
| Q12 | **Attendance:** is GPS check-in in use today (`office_location` set)? Should the app be the *only* way to check in by GPS? How should mock locations / rooted devices be treated? | The web sends `Permissions-Policy: geolocation=()`, which blocks the browser Geolocation API the web page calls — GPS check-in may only work from the app | Use the server rules as they are; report mock-location as unsupported in v1 |
| Q13 | Should **HR tools** (team board, points, adjustments, punching for others) be in the app or stay on the web? | Phase 5 scope | Later, simplified |
| Q14 | **Managers:** are dashboards needed on mobile, or are approvals + notifications enough at first? | Phase 5 priority | Approvals first; dashboards in Phase 5 |
| Q15 | **Unified inbox on mobile?** It is already phone-shaped on the web but has no push for inbound messages. | Phase 6 + backend G11 | Not in v1 |
| Q16 | **Ads on mobile?** Read-only monitoring, or also pause/resume and budget changes from a phone? | Risk of costly actions from a small screen | Read-only, Phase 6 |
| Q17 | **AI workflows on mobile?** List + run + follow a run, or nothing? | Phase 6 | Nothing in v1; approval nodes arrive through the approvals inbox anyway |
| Q18 | **Journal entries, invoices creation, payroll preparation** from the phone? | Financial data entry on a small screen | Read and approve only; creation stays on the web (invoices: simplified editor in Phase 5) |
| Q19 | **Password reset and first-time activation** inside the app (needs app links), or keep on the web as documented? | Onboarding experience | Web, as documented |
| Q20 | **Tablet support** — phone layouts scaled, or dedicated two-pane layouts? | Layout effort | Phone-first; tablets get wider cards, two-pane later |
| Q21 | **Minimum OS versions.** | Device coverage in Egypt vs. plugin requirements | Android 7.0 (API 24), iOS 13 — confirm in Phase 1 against plugin minimums |
| Q22 | **Arabic copy style.** The web mixes formal Arabic and Egyptian colloquial. Which register for the app? | New UI strings | Follow the web's existing wording where it exists; formal otherwise |
| Q23 | **Analytics / crash reporting** (e.g. Firebase Crashlytics) — allowed for an internal app? | Privacy policy, store declarations | Crash reporting on, no behavioural analytics |
| Q24 | **Distribution:** public stores, or private (managed Google Play / TestFlight / enterprise)? | Review requirements, forced-update flow | Public stores with sign-in required |

## 3. Technical questions for the backend owner

| # | Question | Evidence |
|---|---|---|
| T1 | Is returning **all settings to every account** intentional (`office_location`, `attendance_networks`, penalties)? May the mobile payload be reduced? | `AuthController.php:259`, `SystemController.php:60-63` |
| T2 | Stale stage thresholds after "simple work statuses" — confirm they are bugs (overdue reminders, home requests, dashboard attention, Jira mapping). | `routes/console.php:61`, `MyWork.php:14`, `DashboardController.php:73,82`, `Metrics.php:176,227`, `JiraImport.php:28-40` |
| T3 | Do un-named throttles share one per-user counter (uploads vs. punch)? | `routes/api.php` — inferred, not tested |
| T4 | `datetime` fields are returned without an offset (`Y-m-d\TH:i`). Company time? | `RecordPresenter.php:170` |
| T5 | Will `catalog.version` ever be bumped, or is the ETag the only change signal? | `catalog.json` (`version: 1`) |
| T6 | Is the Firebase project already created? Who owns it? The live server reports `push_enabled: false`. | live `GET /app/config` |
| T7 | Is 200 MB the intended upload limit for phones? Are PHP / web-server limits aligned with it? | live `attachment_max_kb: 204800` |
| T8 | Are `SANCTUM_STATEFUL_DOMAINS`, `SESSION_DOMAIN` and trusted proxies set as the README prescribes? (Affects the client IP used for the office-network check behind a proxy.) | not visible from outside |
| T9 | Can `docs/openapi.json` be regenerated and extended to dashboards, inbox, bookmarks and attendance board/points when those phases are scheduled? | `app/Console/Commands/ApiDocs.php` |
| T10 | Should the app expect more catalog changes soon (the repo's last commit is dated the day of this analysis)? | `git log -1` |
| T11 | Is the missing `AdsController::account` method a known issue? | `routes/api.php:99` |
| T12 | Which holidays are configured (`ERP_HOLIDAYS`)? There is no UI for them. | `config/erp.php:60-65` |

## 4. Assumptions made in these documents

| # | Assumption | Used in |
|---|---|---|
| A1 | Production is the code at `main` commit `c788075` or close to it. Verified only for the public surface (`/app/config` shape, `/auth/token` route, login page). | all |
| A2 | Sanctum package defaults apply (no `config/sanctum.php` in the repo; vendor code was not installed). | `AUTHENTICATION_AND_SECURITY.md` |
| A3 | The live permission matrix equals `Permissions::defaults()`; it is editable by Super Admin and may differ. | `PERMISSIONS_AND_BUSINESS_RULES.md`, `MODULES_AND_FEATURES.md` |
| A4 | Team of two Flutter developers with part-time design and QA. | `MIGRATION_ROADMAP.md` sizes |
| A5 | The backend team can deliver small additive changes. | `MOBILE_API_REQUIREMENTS.md` |
| A6 | IBM Plex Sans Arabic and IBM Plex Mono may be bundled in the app (SIL Open Font License). | `DESIGN_SYSTEM.md`, `ASSETS_INVENTORY.md` |

## 5. Limitations of this discovery

| Limitation | Effect |
|---|---|
| **No test account** was provided; only public endpoints and the login page of the live site were examined. | Behaviour behind sign-in is documented from source code, not from observation. Live data, real permission matrix and real settings are unknown. |
| The **backend test suite was not run** (dependencies were not installed in the read-only clone). | "Pinned by test" means the test source asserts it. Tests that still encode obsolete stage numbers were not executed. |
| The **web client was not built or run** locally. | Web behaviour is from reading the React source and from the live login page. |
| The live login page was viewed in **dark theme only** (the OS preference); light theme values come from the CSS source. | Light-theme rendering not visually confirmed. |
| The ERP source is **not stored next to the Flutter project**; it was cloned read-only into a temporary folder. | Re-clone from GitHub when source access is needed again. |
| The **legacy prototype** (`../index.html`, `../src`) mentioned in the brief is **not present** in the provided folder or repository. | Nothing was taken from it; no risk of confusing it with production. |
| The copies of `mobile-api.md` and `openapi.json` next to the Flutter project are **older** than the repository's. | Use the repository versions; prefer code over both. |
| Large desktop-only React files (ads builders, import/export, settings, flow editor) were read by delegated readers and cross-checked by endpoint, not line by line by one person. | Contracts for those areas are reliable at the endpoint level; UI details may be incomplete. They are out of mobile scope. |
