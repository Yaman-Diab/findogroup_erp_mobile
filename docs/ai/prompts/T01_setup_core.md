# T01 — Project setup & core
Phase: 1 Foundation · Depends on: -

## Start
1. `python tools/progress.py start T01` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Turn the fresh `flutter create` project into the architectural foundation. No real UI yet.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T01): <step>"`, `python tools/progress.py note T01 "resume at step N+1"`)
1. pubspec.yaml: allowed packages only (CONVENTIONS §2), font family `IBMPlexSansArabic` weights 400/500/600/700 from `assets/fonts` (list the folder first and match the real file names, e.g. IBMPlexSansArabic-Regular.ttf), assets `assets/mock/` and `assets/translations/`. Remove the default counter app and widget_test.
2. analysis_options.yaml per CONVENTIONS §6 (flutter_lints + strict-casts/inference/raw-types + the listed rules).
3. Create the folder skeleton from CONVENTIONS §5 (use `.gitkeep` for empty dirs). Check `.gitignore` is sane; do not commit build output.
4. core: `config/AppConfig` (isMock, appName, currency `EGP`, defaultLocale `ar`), `clock/Clock` (+ `SystemClock`, `FixedClock`; mock base date 2026-12-08), `result/Result` (sealed Ok/Err) + `guard()`, `error/Failure` (sealed: Offline, Server, Unauthorized, Forbidden, NotFound, Conflict, Validation(fieldErrors), Unknown) + `FailureMapper`, `state/LoadStatus`.
5. l10n: easy_localization wiring (ar default, en), `assets/translations/ar.json` + `en.json` with `common.*` keys only (app_name, retry, cancel, save, delete, search, loading, error_generic, empty_generic, ok, yes, no, back).
6. `app/di.dart` with `GetIt sl`, `setupCoreDependencies()`; `main.dart` (ensureInitialized, EasyLocalization, ScreenUtilInit 390x844 minTextAdapt, MaterialApp.router with a temporary one-screen router showing the app name).
7. Tests: architecture import rule (core must not import app/features; features must not import app), localization key parity ar/en, DI resolves every registration, Result/guard unit tests, FixedClock test.
8. Add `docs/ai/PROGRESS.md` assumption: Latin digits in both languages; currency symbol `ج.م` (ar) / `EGP` (en).

## Acceptance
- `tools/check` PASS; app boots to the temporary screen in Arabic RTL (verify via widget test).
- No packages outside the allowed list. Folder skeleton matches CONVENTIONS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T01: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T01` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
