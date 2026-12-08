# STATUS

_Last updated: 2026-12-08 (motion added to the module screens)_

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
