# CONVENTIONS (architecture, packages, folders, testing)

## 1. Product
Mobile Flutter app (Android + iOS) mirroring the FindoGroup ERP web UI. Default language Arabic (RTL), English (LTR). Light theme only.
Currency EGP. Numbers use Latin digits in both languages (assumption; log it once in T01).
Navigation = side drawer (sidebar) from the start edge (left in English, right in Arabic) — no bottom tabs.
UI-only phase: data from `assets/mock/*.json` through `FakeRecordsRepository`. The real API replaces it later (T31 documents how).

## 2. Packages
Allowed: flutter_bloc, equatable, get_it, go_router, easy_localization, flutter_screenutil, intl.
Dev: bloc_test, mocktail, flutter_test, flutter_lints.
Allowed from T20 only: fl_chart (charts). Anything else: log a decision with `progress.py assume` and prefer a small custom widget.
No dio/http, no google_fonts (font bundled), no image_picker/file_picker/url_launcher (attachments and links are mocked in the UI).

## 3. Architecture
- Layers: `app/` may import `core/` and `features/`. `features/*` may import `core/`. `core/` imports neither `app/` nor `features/`.
  A test (T01) scans imports and fails on violations.
- Per feature: `domain/` (entities, repository interfaces, services — only real logic), `data/` (datasources, models, repository impls),
  `presentation/` (`cubit/`, `pages/`, `widgets/`). No use-case classes that only forward a call.
- State: flutter_bloc, **one Cubit per screen**; state = `final class` with Equatable + `copyWith` + `LoadStatus` (loading, ready, failure).
  Cubits catch nothing: repositories return `Result<T>` (sealed `Ok`/`Err`), failures are a sealed `Failure`, mapped once in `FailureMapper`,
  UI shows `Failure.localizedMessage`-style text from translations.
- DI: get_it, manual. `setupCoreDependencies()` + one `registerXxx()` per feature, all called from `app/di.dart`.
  Cubits = `registerFactory`; everything else `registerLazySingleton`. A test resolves every registration.
- Navigation: go_router, one `ShellRoute` (sidebar + header) generated from `module_registry.dart`. Detail/form routes live inside the shell:
  `/r/:entity`, `/r/:entity/new`, `/r/:entity/:id`, `/r/:entity/:id/edit`. Sensitive data via `extra`, not URLs.
  Route order matters: put `/new` before `/:id`.
- Mock mode: `AppConfig.isMock = true`. `FakeRecordsRepository` mimics the API semantics (filters, search, paging, refs, abilities,
  transitions, decisions, lock_version 409, latency). Every guessed shape carries `// ASSUMPTION(api): ...` and a line in PROGRESS.md.
- Time: all "now/today" go through an injected `Clock` (mock base date 2026-12-08). Never call `DateTime.now()` in features.
- Formatting helpers in `core/format`: money (EGP; `ج.م` in ar, `EGP` in en), date, percent, number, relative due ("in 3 days / overdue 2 days").

## 4. Generic record engine (built in T06–T11, reused by almost every screen)
`EntityConfig` (key, label key, icon, stages with tones, fields with types, required, card fields, owner/date fields, approval/kanban flags,
related entities) → `RecordListView`, `RecordDetailPage`, `RecordFormPage`, `PipelineBoard`, sheets and pickers.
Custom screens only add what the generic ones cannot do. A screen = `ModuleItemDef.screenBuilder` in the registry.

## 5. Folder layout
```
lib/main.dart
lib/app/            app.dart, di.dart, router/, shell/{module_registry, app_shell, sidebar/, placeholder_page}
lib/core/           config/, clock/, design_system/{tokens,theme,widgets}/, error/, result/, state/, l10n/, format/, data/
lib/features/<name>/ {domain,data,presentation/{cubit,pages,widgets}}
   records/ (engine), workspace/, sales/, clients/, projects/
assets/fonts  assets/mock  assets/translations(ar.json,en.json)
test/{core,di,localization,architecture,app,features,fixtures,helpers}
tools/  docs/
```

## 6. Naming and style
- Files `snake_case.dart`; classes `PascalCase`; private helpers `_x`. Public API documented with one-line `///` only where non-obvious.
- Translation keys: `<feature>.<screen>.<key>` snake_case (e.g. `sales.leads.empty_title`); shared: `common.*`, `nav.*`, `stage.<entity>.<index>`,
  `field.<entity>.<key>`. Arabic plurals via easy_localization plural forms.
- Lints: flutter_lints + strict-casts/inference/raw-types; `prefer_single_quotes`, `directives_ordering`, `always_use_package_imports`,
  `avoid_print`, `unawaited_futures`. No raw `Color(0x...)` / magic sizes outside `core/design_system/tokens` (a test enforces colors).
- Commits: `feat(Txx): …` / `fix(Txx): …` / `test(Txx): …`, one per Build step, local only.

## 7. Testing
- Helpers in `test/helpers`: `pumpApp(tester, widget, {locale, size, textScale})`, `pumpLayoutMatrix(...)` (sizes 320×640 and 430×932 × text scale 1.0 and 1.3 ×
  ar and en; asserts no overflow/exception), `MockSession` presets (pm, sales_manager, developer), fake clock.
- Unit: services/math/validators. Bloc tests with bloc_test + mocktail. Widget tests per screen: states (loading/empty/error/ready) × ar/en.
- Repository tests use `test/fixtures` (small JSON), not the big mock files; one smoke test loads every real mock file.
- Golden tests only for design-system widgets, and only if stable.

## 8. Mock behavior switches (debug only)
`MockBehavior {latency, failNext, offline, role}` is injectable; the gallery page and tests flip it to show error/offline/forbidden states.
