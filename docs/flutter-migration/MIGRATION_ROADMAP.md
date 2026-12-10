# Migration Roadmap

> Phase 0 discovery document — **a proposal awaiting approval.** Based on backend commit `c788075`
> (2026-12-01). Page classes and phase numbers match `MOBILE_FEATURE_MAPPING.md`.
>
> Legend — **[V]** verified fact · **[R]** recommendation · **[A]** assumption · **[?]** open question.

## 1. Shape of the plan

The ERP is schema-driven, so the plan is **engine first, then presets, then bespoke flows** — not
module by module. After Phase 2 the app can already open any record the account may see; later
phases mostly add card presets, polish and the hand-built screens.

```
P0 Discovery ──► P1 Foundation ──► P2 Core daily use ──► P3 Self-service & creative
   (done)                                   │                       │
                                            ▼                       ▼
                                   internal pilot            P4 CRM & workspace ──► P5 Management views
                                                                                         │
                                                                 store release ◄─────────┤
                                                                                         ▼
                                                                                 P6 Extended (optional)
```

Sizes are relative (S ≈ 1 week, M ≈ 2–3 weeks, L ≈ 4–6 weeks) for **two Flutter developers plus
part-time design and QA [A]**. They are for ordering and scoping, not commitments; replace them
once the team and the v1 audience are confirmed.

## 2. Phases

### Phase 0 — Discovery (this phase) — done, pending approval

Deliverables: the 14 documents in `docs/flutter-migration/`. Exit: architecture and v1 scope
approved; open questions that block Phase 1 answered (`OPEN_QUESTIONS.md` §1).

### Phase 1 — Foundation · size L

| Work | Notes |
|---|---|
| Project setup | final app ids, flavors (dev / staging / prod), lints, CI build, folder structure |
| Design system | `AppColors`, `AppTextStyles`, spacing/radii, light + dark themes, IBM Plex fonts, core widgets (button, field, chip, card, sheet, states) — golden tests in ar/en × light/dark |
| Localisation | EasyLocalization (ar default, en), RTL/LTR, number/date/money formatters with Latin digits |
| Networking | Dio client, header and failure interceptors, `{}`/`[]` tolerance, cancel tokens |
| Start-up | `GET /app/config`, forced/optional update, maintenance state, server-time helper |
| Auth and session | sign-in (`POST /auth/token`), secure token storage, `GET /me`, 401 handling, sign-out, forgot password, preferences sync |
| Catalog | `GET /catalog` with ETag, per-user cache, typed model, label helper, permission helpers |
| Routing | go_router shell, guards, bottom navigation driven by session/permissions |

Depends on: test accounts (O3), app identifiers (O4), brand assets (logo vector, app icon).
Exit: a signed-in user lands on an empty role-aware shell in both languages and themes.

### Phase 2 — Core daily use · size L

| Work | Pages / endpoints |
|---|---|
| **Generic records engine** | list (search, filters sheet, sort, paging), detail (sections, related, comments, activity, abilities-driven actions), form (all 19 field types, server-error mapping, `lock_version` + 409 flow), relation picker |
| Attachments | upload queue with progress/cancel, authenticated image loading, viewer, audio/video playback, voice-note recording |
| Home | `GET /home`, `GET /counts`, pinned records, quick create, global search (`GET /search`) |
| Notifications + push | list, mark read / all read, FCM registration, tap → record |
| Approvals | `GET /approvals`, approve / reject with note |
| My tasks | preset list, status change, task card and detail overrides |
| Attendance | today card, check-in/out with location and idempotency key, my month points |
| Account | profile, language, theme, change password, signed-in devices |

Depends on: Phase 1; Firebase configured on the server (O1) and queue worker (O2) for push;
backend fixes D1/D2 recommended (wrong "overdue" pushes otherwise).
Exit: **internal pilot** with developers / QA / designers.

### Phase 3 — Self-service and creative work · size M

Leave (request, my requests, balance — needs G1), expenses with receipt photo, timesheets
("log hours"), my payslips (needs G2 for net pay; privacy screen), design and video requests incl.
requester approval, engineering workflow list (stage-segmented tasks), project task lists.

Depends on: Phase 2; decisions on G1 and G2.

### Phase 4 — CRM and workspace · size M

Leads (call / WhatsApp actions), contacts, opportunities and pipeline (stage list), follow-ups,
client accounts, tickets, employee directory, calendar (agenda + compact month, three scopes),
files and folders, budget increase requests.

Depends on: Phase 2. Mostly presets and card overrides over the engine.

### Phase 5 — Management views · size M–L

Dashboards for each section (KPI cards, one chart type, lists; PM variant), project workspace
(simplified), invoices / payments / budgets (read, approve, simplified line items), contracts and
proposals (view, approve), org chart, remaining class-3 pages of sales, clients, projects, support
and engineering; HR attendance board and team points (simplified).

Depends on: Phases 2–4; chart package decision; OpenAPI/contract notes for dashboards.

### Release hardening (before the first store release) · size M

Accessibility pass (text scale, contrast, screen-reader labels), low-end Android performance pass
(glass/blur budget, list jank), offline read cache and drafts, crash reporting, store assets and
privacy declarations (location, microphone, camera, notifications), forced-update rehearsal,
security review (token storage, screenshots on payslips, logs), backend items D5/D8/O5.

Can be scheduled after Phase 3 or Phase 4 depending on the chosen v1 scope.

### Phase 6 — Extended (optional, each needs a decision) · size per item

| Item | Precondition |
|---|---|
| Unified inbox (chat) | backend push for inbound messages (G11); product decision |
| Ads performance (read-only) | decision on whether pause/budget controls are allowed from a phone |
| AI runs (list, run, follow, approve) | product decision |
| Journal entries, recruitment, reviews, training, assets, QA, builds, releases, knowledge base… | enable generic pages as needed |
| App links for email and reset links | static association files on the domain (G8) |
| Image thumbnails, delta sync | backend G3, G5 |

## 3. Suggested v1 (first store release) **[R]**

**Phases 1–3 + release hardening**: sign-in, home, notifications with push, approvals, my tasks,
attendance, leave, expenses, timesheets, payslips, design/video requests, attachments and voice
notes, generic access to the record types those flows touch. This serves every employee daily and
covers the highest-value manager action (approvals). Phases 4–5 follow as updates.

Alternative: **Phases 1–2 only** as a faster first release (check-in, tasks, approvals,
notifications) if time-to-market matters more than breadth.

## 4. Dependencies

| Dependency | Needed by | Owner |
|---|---|---|
| Approval of this architecture and v1 scope | Phase 1 start | Product owner |
| Test accounts per role + staging or agreed test data | Phase 1 | Product / backend |
| Final app identifiers, developer accounts | Phase 1 (ids), release (accounts) | Product owner |
| Brand assets: vector logo, app icon, splash | Phase 1 | Brand owner |
| Firebase project + server credentials + queue worker | Phase 2 (push) | Backend / DevOps |
| Backend fixes D1, D2 (stale stage thresholds) | Phase 2 pilot | Backend |
| Backend additions G1 (leave balance), G2 (net pay) | Phase 3 | Backend |
| Store URLs and minimum version in settings | Release | Admin |
| Decision on inbox / ads / AI on mobile | Phase 6 | Product owner |

## 5. Main risks

| # | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R1 | Generic screens feel generic for high-traffic work | Medium | High | Bespoke cards/details for ~8 entity types; dedicated flows for attendance, approvals, home |
| R2 | No staging / test accounts → testing against production | High (none provided yet) | High | Make O3 a hard precondition of Phase 1 |
| R3 | Catalog or API changes during development (the repo is active: last commit is the same day as this analysis) | High | Medium | Run-time catalog, tolerant parsing, contract fixtures, a short weekly sync with the backend owner |
| R4 | Documentation drift (README, `mobile-api.md`, OpenAPI cover part of the truth) | Certain | Medium | Treat code as the contract; this folder as the mobile reference; ask for regenerated OpenAPI |
| R5 | Push unreliable (Firebase not configured, worker not running, stale "overdue" reminders) | Medium | High | O1, O2, D1 before pilot; in-app badge refresh on resume as fallback |
| R6 | GPS check-in edge cases (accuracy, mock locations, permission denied, indoor fixes) | Medium | High for HR trust | Server remains the judge; clear messages; office-network fallback already exists; pilot at the real office |
| R7 | Glass/blur visual identity is expensive on low-end Android | Medium | Medium | Blur budget, solid fallbacks, performance pass on a low-end device |
| R8 | Arabic typography and digit formatting differ from the web | Medium | Medium | Central formatters, golden tests, review by a native reader |
| R9 | Large media uploads on mobile networks (200 MB limit, single request) | Medium | Medium | Client size guard, progress and cancel; later resumable uploads |
| R10 | Scope creep toward "all 107 pages" | Medium | High | The class table is the contract for v1; class-4 pages stay hidden |
| R11 | Sensitive data on personal phones (payslips, client data, all settings in the session payload) | Medium | High | Secure storage, cache wipe on sign-out, optional app lock, backend D5 |
| R12 | Backend changes not available in time | Medium | Medium | v1 works without them; G1/G2 features degrade gracefully (hide balance / net pay) |

## 6. Definition of done per phase **[R]**

- Works in Arabic RTL and English LTR, light and dark.
- Every action is gated by `abilities`/`permissions`; every server error is shown with its message.
- No business rule duplicated on the client.
- Unit + bloc tests for new logic; golden tests for new shared widgets.
- Verified on one low-end Android phone, one recent Android phone and one iPhone.
- `STATUS.md` updated.
