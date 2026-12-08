# STATUS

_Last updated: 2026-12-01_

## Current phase

**Phase 0 — discovery and architecture analysis: COMPLETE. Waiting for the user's review and
explicit approval.**

Until the user approves in their own words: no Flutter code, no package installs, no changes to
the scaffold (`lib/`, `android/`, `ios/`, `pubspec.yaml`, …). Only `docs/`, `STATUS.md`,
`CLAUDE.md` and `.claude/` may be written.

## What was done in Phase 0

- Read-only clone of the ERP (`github.com/Moelnabawy8/findo-erp`, `main`, commit `c788075`) into a
  temp folder; catalog analysed by script; record engine, permissions, auth, attendance, routes,
  hooks, migrations, tests and the React client inspected.
- Live site probed without credentials: `GET /api/v1/app/config` (200), `/auth/token` route
  exists, login page, security headers.
- 14 documents written in `docs/flutter-migration/` (English).

## Documents (all written)

`PROJECT_OVERVIEW.md` (start here) · `MODULES_AND_FEATURES.md` · `CATALOG_ANALYSIS.md` ·
`API_REFERENCE.md` · `AUTHENTICATION_AND_SECURITY.md` · `DATA_MODELS.md` ·
`PERMISSIONS_AND_BUSINESS_RULES.md` · `DESIGN_SYSTEM.md` · `ASSETS_INVENTORY.md` ·
`MOBILE_FEATURE_MAPPING.md` · `FLUTTER_ARCHITECTURE.md` · `MOBILE_API_REQUIREMENTS.md` ·
`MIGRATION_ROADMAP.md` · `OPEN_QUESTIONS.md`

## Key conclusions

- 13 modules · 107 pages · 70 record types · 392 fields · 21 stage sets · 11 roles · 96 routes.
- Mobile auth (bearer token per device), run-time catalog (`GET /catalog`), forced-update config
  and push registration **already exist** in the backend → no backend change needed to start.
- 69 of 107 pages are one generic records screen → build one schema-driven engine + a few bespoke
  flows (home, approvals, notifications, attendance, leave, tasks, design/video requests).
- Page classification: 14 full · 29 simplified · 39 generic · 18 desktop-only · 7 to discuss.
- Proposed v1 = roadmap Phases 1–3 + release hardening.

## Waiting on the user (see `docs/flutter-migration/OPEN_QUESTIONS.md` §1)

1. Approve the architecture (`FLUTTER_ARCHITECTURE.md`).
2. Confirm v1 scope and first audience.
3. Test accounts per role + staging environment (none provided so far).
4. Final app id / bundle id, display name, brand assets (vector logo, app icon).
5. Whether the ERP team can make small backend changes (leave balance, net pay, stale stage
   thresholds, Firebase credentials for push).

## Not done / limitations

- Nothing behind sign-in was exercised on the live site (no test account).
- Backend tests were not run; the web client was not built.
- Light theme not visually confirmed on the live site (only dark was rendered).

## Next step after approval — Phase 1 (Foundation)

Project setup and flavors → design tokens and core widgets → localisation (ar/en) → Dio client and
failure mapping → start-up/forced update → sign-in and session → catalog → router shell.
Details: `docs/flutter-migration/MIGRATION_ROADMAP.md`.

## How to resume in a new session

1. Read this file and `CLAUDE.md`.
2. If source access is needed: `git clone --depth 1 https://github.com/Moelnabawy8/findo-erp.git`
   into a temp folder (the earlier clone lived in a session scratch folder and may be gone).
   Note the commit: the docs describe `c788075`; re-check anything that changed since.
3. Do not start Phase 1 without the user's explicit approval.
