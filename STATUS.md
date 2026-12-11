# STATUS

_Last updated: 2026-12-11 (Today + Attendance tabs: steps 1–4 and 6 of 7 done; sidebar removed, More tab, floating bottom bar; Today screen and polish remain)_

## Today + Attendance bottom-nav tabs (user request 2026-12-11) — steps 1, 2, 3, 4, 6 of 7 done

Reference: `Findo-ERP-Mobile-App/Findo-ERP-Mobile-Prototype.html` (screens `today()`,
`attendance()`, `dock()`) and the root `mobile-api.md` + `API_REFERENCE.md` §5–§6.
Plan (7 steps): 1 data layer · 2 Cubits · 3 shared widgets · 4 Attendance screen ·
5 Today screen · 6 navigation (5 tabs, back/top bar) · 7 translations + tests.

**User decision 2026-12-11:** the six things the API does not provide stay **FAKE** in the mock
(1 check-in opening time, 2 shift end, 3 daily/weekly attendance %, 4 recent-files count,
5 weekly-activity chart, 6 Today stat counts as one call). They are marked `FAKE` in
`attendance_extras.dart`, `today_models.dart` and the fakes; they must become backend requests in
`MOBILE_API_REQUIREMENTS.md` (not yet written) or be dropped before wiring.

API gap report for both tabs (2026-12-11): `docs/flutter-migration/MOBILE_API_REQUIREMENTS.md` §4.1
(A1–A9, T1–T12, requests G16–G20). Key finding: the server has **no check-in opening time**
(any self check-in before the cut-off is accepted), so the "before opening" state needs G16 decided.

Step 1 (done): `lib/features/workspace/domain/` — `clock_time.dart`, `attendance_today.dart`
(`AttendanceToday`, `AttendanceRecord`, `Geofence`, `Brief`, `ServerTime`, `PunchRequest`),
`attendance_extras.dart` (FAKE), `attendance_repository.dart`, `today_models.dart`,
`today_repository.dart`; `data/fake_attendance_repository.dart` (9 prototype scenarios, plays the
server's punch rules, idempotency replay, 422 on `action`), `data/fake_today_repository.dart`;
`lib/core/id/uuid.dart`; DI `registerWorkspace`; `attendance.errors.*` keys; en.json gained the
missing `attendance` / `bottom_nav` keys. 14 new tests.

Step 2 (done): `presentation/cubit/attendance_cubit.dart` — `AttendanceState` with `ShiftPhase`
(onLeave · early · ready · late · checkedIn · completed · cutoff, display-only reading of the
server's answer), `nextAction`, `needsLocation`, `shownTime`; `punch()` returns `bool`, keeps the
`Idempotency-Key` across a dropped connection and drops it once the server answered; refusals
kept as `punchFailure` (server message on `action`). No timers in the Cubit (reload on refresh /
resume instead). `presentation/cubit/today_cubit.dart` — `TodayAudience` (employee → `tasks`,
manager → `approvals`), optional sections (`counts`, `extras`, `project`) hide on failure.
Both registered in `registerWorkspace` (audience from the mock role until `/me` is wired).
The draft model `attendance_models.dart` was deleted; draft widgets/page were adapted minimally
(no confirm sheet, no location fix, SnackBar for results — step 4 redoes them). 19 new tests.

Step 3 (done): `lib/core/design_system/widgets/` — `hero_card.dart` (`HeroCard`, `HeroAction`,
`HeroBadgeTone`), `metric_tiles_row.dart` (`MetricTile(s)Row`, `MetricTint`),
`quick_tiles_grid.dart`, `week_bars_card.dart` (selectable bars, badge = selected % or summary),
`confirm_sheet.dart` (`showConfirmSheet` → bool). Feature-agnostic (strings and numbers only).
New tokens: `AppColors.heroChip/heroOutline/heroStripe`, `AppTextStyles.display` →
`displaySmall`, `AppMotion.quick`, icons `info/location/team/history/leave/trend`. Gallery
section "Dashboard blocks". 6 new tests (8-combination layout matrix, taps, busy, semantics,
bar selection, sheet result). The draft attendance card now uses the hero tokens (colour test
passes). Now: 109 pass / 14 fail (app_shell ×13 + registry count, draft navigation → step 6).

Real response used (2026-12-11): the user ran `GET /attendance/today` on the live server.
It has two keys missing from every doc: `opens` ("09:00", the check-in opening time — G16 is
answered) and `recent` (`[{date, check_in, check_out, status}]`, snake_case). The model, the
mock (`todayJson()` returns that exact shape) and a fixture test follow it. `punch()` now
returns `Result<void>` (the 200 body is unspecified in `openapi.json`); the Cubit reloads today.
The week chart rows come from `recent`; only the ratios/percent stay FAKE.

Step 4 (done): `features/workspace/presentation/pages/attendance_page.dart` (`AttendancePage`
takes a Cubit factory from the router) + `widgets/shift_hero.dart` (state → `HeroCard`, every
phase, offline card with retry). Confirm sheet before each punch, toast with the result or the
server's refusal, pull-to-refresh, reload on app resume. Draft widgets deleted. No location
package: a geofenced office shows a hint and the server's refusal (package needs approval).

Step 6 (done): `AppShell` keeps the sidebar drawer **and** adds `AppBottomNav` (Today ·
Attendance · My tasks · Projects · More; "More" opens the drawer). Attendance is a shell route
`/attendance` (+ `/history`, `/leave` as "coming soon"), not a registry item, so the registry is
back to 4 modules / 33 items with Today first. `shell_routes.dart` gives titles and the back
target of sub-pages. Bottom bar rebuilt on tokens. The draft's Projects tab → projects list was
kept; the shell test now loads the `projects/clients/contracts` mocks it needs.

No sidebar, floating bar (user request 2026-12-11): the sidebar drawer and everything it used
are gone (`lib/app/shell/sidebar/`, `SidebarCubit`, the menu button, `AppPageHeader.onMenuPressed`,
`common.open_menu`, `AppIcons.menu`, `AppSpacing.sidebar*`). "More" is now a real tab:
`/more` → `shell/more/more_page.dart` (every module and its pages, with the badge counts, then the
language toggle and version). `NavBadgesCubit` moved to `shell/nav_badges_cubit.dart`. Tab roots
have no leading button. Other pages get a back button that pops like the system back gesture
(so the form's unsaved-changes guard still asks) or goes to `ShellRoutes.parentOf` (More by default).
The shell's `Scaffold` uses `extendBody`, so pages scroll on behind the bottom bar. Every
scrolling page ends with `context.bottomInset` (new in `theme_context.dart`) of free space:
attendance, More, the record list and the record detail. The record form already sits above
the bar.

`docs/api/openapi.json` (edited on the user's request, although its README says not to): the
`GET /attendance/today` 200 now references new schemas `AttendanceToday` and
`AttendanceDaySummary`, built from the live Postman response (personal values redacted in the
example). A backend `erp:openapi` regeneration would drop this until the backend documents it.

**All 132 tests pass; `flutter analyze` clean.** (The sidebar Cubit test was removed. The drawer
tests are now More tests: navigation and back, language, badges, and an 8-case layout matrix
that checks the page scrolls clear of the floating bar.)

Note: `docs/flutter-migration/MOBILE_API_REQUIREMENTS.md` was deleted from the working tree
outside this session's edits (with its uncommitted §4.1 gap report). Not restored — ask the user.

(Historical) Pre-existing draft (uncommitted, not by this session): attendance page/widgets, bottom nav,
registry entry. **15 tests still fail because of that draft** (app_shell ×13: missing
`nav.workspace.attendance` key and the attendance entry is now the first registry item; registry
count 34 vs 33; raw colours in `attendance_hero_card.dart`) — fixed in steps 4 and 6.
Now: 102 pass / 15 fail; `flutter analyze` clean.

## Current phase

**Phase 1 — Foundation: STARTED (partial).** The user approved starting on 2026-12-08. The
architecture in `docs/flutter-migration/FLUTTER_ARCHITECTURE.md` is the working plan; v1 is
proposed as Phases 1–2 for an internal pilot, Phase 3 after (needs backend items G1/G2).

Phase 0 (discovery, 14 documents in `docs/flutter-migration/`) is complete.

## Direction (user decision, 2026-12-08): UI only, mock data, no API wiring for now

- Build screens against **mock data** behind the same repository interfaces the architecture
  defines (`FLUTTER_ARCHITECTURE.md` §3–§5), so a Dio-backed implementation can replace the mock
  later without touching Cubits or widgets.
- Mock data must mirror the real shapes (catalog, list/detail envelopes, `abilities`, `refs`,
  `{}` vs `[]`) from `docs/flutter-migration/DATA_MODELS.md` / `API_REFERENCE.md` — never invent
  fields. Keep it in one place (`lib/core/mock/` or per-feature `data/mock/`), clearly labelled.
- Do **not** call the live server and do not wire Dio yet. Test accounts are no longer a blocker
  for UI work (they will be again when real wiring starts).
- `Desktop\mobile-api.md` and `Desktop\openapi.json` are the **older copies** (they still say 8
  task stages, leave via `transition {status:1}`, 10 MB uploads). The repo's versions and the code
  win; `docs/flutter-migration/` already records the differences.

## Scope decision (user, 2026-12-08): four modules first

From a screenshot of the web sidebar the user circled the modules to build first:
**Engineering & IT (`engineering`), Service desk (`support`), Client accounts (`am`),
Marketing (`marketing`)** — listed in `lib/core/config/mobile_scope.dart`. A fifth circled item at
the bottom of the screenshot was cut off and is **unidentified** (probably Admin & settings) — it is
**not** included until the user confirms. Every other catalog module stays hidden.

## Done so far (UI-only, mock data — all verified: `flutter analyze` clean, 57 tests pass)

- **Foundation:** packages (`flutter_bloc`, `equatable`, `get_it`, `go_router`,
  `easy_localization`, `dio` + `flutter_secure_storage` + `flutter_screenutil` declared but unused),
  design tokens (`lib/core/theme/`), EasyLocalization ar/en, `get_it` root, formatters with Latin
  digits (`lib/core/l10n/formatters.dart`).
- **Catalog-driven engine** (`lib/core/catalog/`): the **real** `catalog.json` (backend commit
  `b50fa1a`, 2026-12-06) is bundled at `assets/mock/catalog.json` and parsed into typed
  `Catalog/ModuleDef/PageDef/EntityDef/FieldDef`. `CatalogRepository` (mock reads the asset) →
  `CatalogCubit` → `CatalogGate` widget. Stage labels always come from `catalog.stages`.
- **Generic records** (`lib/features/records/`): one `RecordsRepository` interface
  (list/detail/transition/decide/addComment) + `MockRecordsRepository` that generates rows from the
  real catalog in the wire shape and plays the server's role (abilities, catalog transitions,
  approval decisions, messages in the active language). UI: `RecordListView` (search, stage pills,
  paging, pull-to-refresh, skeleton/empty/error), `RecordCard`, `RecordDetailScreen` (header,
  approve/reject sheet, "move to" from `abilities.transitions`, fields via `FieldValueFormatter`,
  comments, activity), `CreativeApprovalsView` (design + video requests pending a decision).
- **Page → screen resolver** (`features/modules/presentation/page_target.dart`): entity kinds → list;
  `board:tasks` → tasks; `ads` → campaigns filtered by platform; `publish` → `publishing`;
  `creativeApprovals` → two tabs; `dash` → "coming soon". Screens: `ModulesScreen` (home),
  `ModuleScreen`, `PageScreen`.
- **Auth & app frame:** mock `AuthRepository` (any valid email + password ≥ 6 chars signs in;
  shorter → 422 on `email`; email containing `locked` → lock message; demo user is a PM), `SessionCubit`,
  `SignInCubit`, `SignInScreen` (+ forgot-password sheet), `SplashScreen`, `AccountScreen` (profile,
  language, theme, sign-out with confirm), go_router with a session guard (`/splash`, `/sign-in`,
  `/modules`, `/m/:module`, `/m/:module/:page`, `/r/:type/:id`, `/account`).
- **Tests (57):** tokens/theme, catalog parsing + page resolver, formatters, mock server rules,
  list/detail cubits (paging, filters, search debounce, bus refresh, approvals), sign-in cubit,
  and a widget flow (sign-in validation, RTL, modules → tickets → detail, dashboards "coming soon",
  creative approvals tabs, sign-out).
- Baseline committed and pushed to `main` of `Yaman-Diab/findogroup_erp_mobile` (2026-12-08).
  The repo is **public** and the push includes the ERP's `catalog.json` and the discovery docs; the
  user was told and chose to push while public. Never add secrets or real data to this repo.

## Added after the baseline push (2026-12-08)

- **Font bundled:** IBM Plex Sans Arabic 400/500/600/700 + `OFL.txt` in `assets/fonts/`, from
  `github.com/google/fonts` (`ofl/ibmplexsansarabic`), user-approved.
- Fixed two defects found by rendering screens to images: dates showed Arabic-Indic digits in the
  running app (Flutter's localizations override intl's `ar` symbols); the status pill floated mid-card.
- 60 tests pass, `flutter analyze` clean. Screens were seen as test renders (Arabic, light theme
  only) — still **not run on a device/emulator**; dark theme and English not looked at.

## Motion (2026-12-08, user-approved: both proposed batches)

- 76 tests pass, `flutter analyze` clean.

- No new packages. Values in `lib/core/theme/app_motion.dart` (DESIGN_SYSTEM.md §9); primitives in
  `lib/core/widgets/motion.dart` (`FadeIn`, `RiseIn`, `GrowIn`, `Shake`, `Swap`, `SmoothSize`),
  plus `SegmentedPill`, `showAppSheet` (every bottom sheet) and `AppHaptics`.
- Where: button press (1px), status pill swap + collapsing actions after a decision/move, shake on
  refused sign-in / empty required field, sheets 300/200ms, home grid arrival, list and detail fade-in,
  filter pills, sliding pill for language/theme, new comment growing in. Light haptic on an accepted
  decision/move, firmer on a refusal.
- Reduced motion = OS setting **or** the new account switch (applied once through `MediaQuery` in
  `app.dart`; stored locally, to be mirrored to `preferences.reducedMotion` when the API is wired).
  Page transitions stay native; only Android swaps to a plain fade under reduced motion.
- Deliberately still: no animation on list items while scrolling, no animated background or blur,
  count-up/bar animations wait for dashboards.
- Also fixed: mock comment/activity ids could repeat (`1` and `10` padded to the same string).
- **Not verified on a device:** smoothness, haptics and the iOS look have only been tested in
  widget tests and static renders.

## Not done yet in Phase 1

- Golden tests (ar/en × light/dark) — not written; the screens were checked by widget tests only,
  **not visually on a device/emulator** in this session.
- Create / edit forms (catalog-driven field forms, `lock_version` PATCH), delete, attachments,
  notifications, dashboards (`dash`), AM calendar view — deferred (read + approve + move + comment only).
- Dio `ApiClient`, header + failure interceptors, `{}`/`[]` tolerance (can be done offline against
  mocks).
- Real wiring: start-up (`GET /app/config`), `POST /auth/token`, `GET /me`, `GET /catalog` + ETag,
  real records calls — **blocked on test accounts**, and on the user lifting the UI-only rule.
- Flavors (dev/staging/prod), final application id, app icon / splash.

## Waiting on the user (see `docs/flutter-migration/OPEN_QUESTIONS.md` §1)

0. **Which module is the fifth circled item** at the bottom of the web sidebar screenshot (cut off).
   Also: should create/edit forms be the next slice, or the dashboards?

1. **Test accounts per role + staging** — nothing behind sign-in has ever been verified.
2. Final app id / bundle id (now `com.example.findogroup_erp_mobile`), display name, brand assets
   (vector logo, app icon).
3. Whether the ERP team can make small backend changes (leave balance G1, net pay G2, stale stage
   thresholds D1/D2, Firebase credentials for push).
4. Confirm v1 = Phases 1–2 (pilot) then 3, or 1–3 together.

## Key conclusions (Phase 0)

- 13 modules · 107 pages · 70 record types · 392 fields · 21 stage sets · 11 roles · 96 routes
  (backend commit `c788075`, 2026-12-01 — **re-check the repo for newer commits before the
  catalog work**).
- **Catalog drift:** the backend is now at `b50fa1a` (2026-12-06): 72 entities / 22 stage sets (docs
  say 70 / 21) and two new marketing pages (`publish` → `publishing`, `content` → `socialPosts`,
  both readonly). The docs in `docs/flutter-migration/` still describe `c788075` — re-check them
  before real wiring.
- Mobile auth (bearer token per device), run-time catalog (`GET /catalog`), forced-update config
  and push registration already exist in the backend → no backend change needed to start.
- 69 of 107 pages are one generic records screen → one schema-driven engine + a few bespoke flows.
- Page classification: 14 full · 29 simplified · 39 generic · 18 desktop-only · 7 to discuss.

## Limitations

- Nothing behind sign-in was exercised on the live site (no test account). The built-in browser
  could not open the live site in the 2026-12-08 session (site approval not granted).
- Backend tests were not run; the web client was not built.
- Light theme not visually confirmed on the live site (only dark was rendered).
- The scaffold was created by the user before Phase 0 (Flutter 3.41.6, Dart 3.11.4, all six
  platform folders); it is still the original default identity.

## How to resume in a new session

1. Read this file and `CLAUDE.md`.
2. If backend source is needed: `git clone --depth 1 https://github.com/Moelnabawy8/findo-erp.git`
   into a temp folder; the docs describe `c788075`.
3. Next work item once the user answers: confirm the fifth module → create/edit forms (catalog
   driven) → Dio client (mock-tested) → real sign-in / catalog when accounts exist.
4. Run `flutter analyze` and `flutter test` before saying anything is done.
