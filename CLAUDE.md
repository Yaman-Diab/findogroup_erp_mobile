# FindoGroup ERP — Mobile (Flutter)

Native Flutter app (Android + iOS) for the existing FindoGroup ERP. **Read `STATUS.md` first** —
it says which phase we are in and what is allowed right now.

## Where things are

| What | Where |
|---|---|
| Current phase, progress, next steps | `STATUS.md` (keep it current — update at the end of every session) |
| Discovery documents (14) | `docs/flutter-migration/` — start with `PROJECT_OVERVIEW.md` |
| ERP backend + web source (Laravel 12 + React 19) | **not on this machine's project folder**: `https://github.com/Moelnabawy8/findo-erp` (branch `main`). Clone it read-only into a temp/scratch folder when source access is needed. |
| Live system | `https://erpnew.findosystem.com` · API base `/api/v1` |
| Older API docs copies | `../mobile-api.md`, `../openapi.json` — **stale**; prefer the repo's `docs/mobile-api.md` and `docs/openapi.json`, and prefer the code over both |

## Facts worth not re-deriving (verified at backend commit `c788075`, 2026-12-01)

- Catalog-driven ERP: `resources/erp/catalog.json` = **13 modules, 107 pages, 70 record types,
  21 stage sets, 11 roles** (the README's 12/99/67 is outdated).
- The mobile app gets the catalog at run time: `GET /catalog` (permission-filtered, ETag).
- Mobile auth already exists: `POST /auth/token` → Sanctum bearer token per device (90 days),
  no cookies, no CSRF. 401 → delete token → sign-in.
- One generic records API: `/records/{type}` (list, detail, create, `PATCH` with `lock_version`,
  delete, `transition`, `decision`, `comments`, `options`). 69 of the 107 pages are this one screen.
- All business rules are server-side (permissions, four-eyes approvals, freezes, leave balances,
  attendance time/geofence, totals). The app shows the server's 403/409/422 messages verbatim.
- Empty maps come back as `[]` (PHP) — parse `{}` and `[]` alike.
- `status` and `enum` values are zero-based indexes into `catalog.stages`; never hard-code them.
  Tasks have 3 stages and design/video requests 4 (older docs say 8 and 7).
- No realtime channel: polling + FCM push (`data = {notification_id, type, id}`).
- Visual identity: IBM Plex Sans Arabic, glass surfaces over a peach→blue-grey gradient,
  pill controls, terracotta primary. Tokens: `docs/flutter-migration/DESIGN_SYSTEM.md`.

## Working agreements

- **Language:** documentation files in **English**; chat replies and end-of-task reports to the
  user in **Arabic**.
- **Phase gate:** Phase 1 (Foundation) was approved on 2026-12-08; its scope and what still needs
  the user's go-ahead (fonts download, app id change, Phase 2+, commits/pushes, anything needing a
  signed-in session) are in `STATUS.md` and `.claude/rules/phase-gate.md`. Run `flutter analyze`
  and `flutter test` before claiming work is done.
- **UI-only for now (user decision 2026-12-08):** screens run on mock data that mirrors the real
  API shapes, behind repository interfaces; no live API calls and no Dio wiring until the user
  says so. See `STATUS.md` → Direction.
- **Never modify the ERP** (Laravel/React/database/production data). Backend changes are proposed
  in `docs/flutter-migration/MOBILE_API_REQUIREMENTS.md` and need the backend owner's approval.
- **Never invent an API contract.** If the docs here do not cover it, read the controller.
- **Never duplicate a business rule in Dart.** Client checks are limited to what the catalog states
  (required, type, length, range).
- **No secrets** in code, docs, logs or chat. Never type real passwords into the live system.
- Mark statements in docs as verified / inferred / recommendation / unresolved.

## Stack (architecture approved 2026-12-08; details change only with the user's say-so)

Flutter · flutter_bloc (Cubit) · Dio · repository pattern · thin clean architecture, feature-first ·
get_it · go_router · EasyLocalization (ar/en, RTL/LTR) · flutter_secure_storage ·
cached_network_image · firebase_messaging. Details and trade-offs:
`docs/flutter-migration/FLUTTER_ARCHITECTURE.md`.
