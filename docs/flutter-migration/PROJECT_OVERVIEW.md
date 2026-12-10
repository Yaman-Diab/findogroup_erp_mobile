# Project Overview

> Phase 0 discovery document — the entry point to this folder. Source commit inspected: `c788075`
> (2026-12-01, branch `main`) of `github.com/Moelnabawy8/findo-erp`. Live system:
> `https://erpnew.findosystem.com`.
>
> Legend used across all documents — **[V]** verified in source or on the live site ·
> **[I]** inferred from code · **[R]** recommendation · **[?]** unresolved.

## 1. What FindoGroup ERP is **[V]**

An internal operations system for FindoGroup covering sales and CRM, clients and contracts, project
delivery, engineering, service desk, account management for social-media clients, paid marketing,
finance, HR, communications, AI workflows and administration — in Arabic (RTL, default) and
English (LTR), light and dark.

It is **one Laravel application** that serves a JSON API under `/api/v1` and a React single-page
app from the same origin. A native mobile contract (bearer tokens, app config, run-time catalog,
push) has already been added to that API; no mobile client exists yet.

### Verified size

| Item | Documentation says | Source says |
|---|---|---|
| Modules | 12 | **13** |
| Pages | 99 | **107** |
| Record types | 67 | **70** |
| Fields | — | 392 |
| Stage / enum sets | — | 21 |
| Roles | — | 11 |
| HTTP routes | — | 96 (90 under `/api/v1`, 6 web) + `/up` |
| Backend PHP (`app/`) | — | ≈ 16 200 lines |
| Web client (`resources/js`) | — | ≈ 22 600 lines, 77 files |
| Feature tests | — | 29 files |

## 2. Technology **[V]**

| Layer | Technology | Notes |
|---|---|---|
| API | Laravel 12, PHP 8.2+, Sanctum 4.4 | `composer.json` |
| Database | MySQL 8 / MariaDB; ULID primary keys; soft deletes everywhere | migrations |
| Auth | Web: session cookie + CSRF. **Mobile: per-device bearer token** (`POST /auth/token`, 90 days) | `routes/api.php:23-28` |
| Queue / schedule | database queue; scheduler for backups, reminders, digest, ad sync | `routes/console.php` |
| Web client | React 19, TypeScript, Vite 7, React Router 7, TanStack Query, react-hook-form, zustand | `package.json` |
| UI | Tailwind CSS 4, Radix, lucide icons, sonner, cmdk | — |
| Motion | GSAP, Lenis, React Bits (CountUp, SplitText, Threads) | reduced-motion aware |
| Specialised | `@xyflow/react` (workflow canvas), dnd-kit (kanban), Recharts, Leaflet (audience map) | — |
| Integrations | Meta / TikTok / LinkedIn ads, WhatsApp / Messenger / Facebook / Instagram inbox, Google Drive storage, Anthropic (AI workflows, simulated by default), Firebase Cloud Messaging | `config/erp.php`, `config/services.php` |
| Hosting (live) | LiteSpeed, HTTPS with HSTS | response headers |

## 3. How it is built — the four ideas that matter

### 3.1 One schema: the catalog

`resources/erp/catalog.json` defines modules, pages, roles, stage sets and every record type with
its fields, required keys, list columns, workflow transitions and approval states. The API
validates and serialises from it, the database was scaffolded from it, the web client renders
navigation, tables, forms and labels from it, and **the mobile app receives it at run time from
`GET /catalog`**, filtered to what the account may see. → `CATALOG_ANALYSIS.md`

### 3.2 One records API

`/api/v1/records/{type}` gives every record type the same list (search, filters, sort, paging),
detail (related records, comments, activity, **abilities**), create, update with optimistic
locking, soft delete with reference protection, stage transition, approve/reject, comments, picker
options and CSV export. 69 of the 107 pages are this one experience. → `API_REFERENCE.md`,
`DATA_MODELS.md`

### 3.3 Rules live on the server

Role × module × action permissions (editable matrix), own-record scoping for narrow roles,
self-service for leave / timesheets / expenses, restricted payroll, the four-eyes approval rule,
freezing of approved financial and HR records, and per-entity hooks for leave balances, attendance,
payroll, invoice balances and more. Clients are told what is possible (`permissions`, per-record
`abilities`) and receive translated 403/409/422 messages. → `PERMISSIONS_AND_BUSINESS_RULES.md`

### 3.4 A small set of hand-built screens

Dashboards, approvals inbox, calendar, attendance, org chart, project workspace, costing, client
portal preview, unified inbox, AI flow editor, ads pages, and three admin tools — 14 page kinds
serving 38 pages. → `MODULES_AND_FEATURES.md`

## 4. What this means for the mobile app

| Finding | Consequence |
|---|---|
| Mobile sign-in, catalog endpoint, forced-update config, push registration and idempotent attendance punches already exist and are tested | **No backend work is needed to start.** → `AUTHENTICATION_AND_SECURITY.md` |
| The system is schema-driven | Build **one generic records engine** (list → detail → form) plus a handful of bespoke flows, instead of 107 screens. → `FLUTTER_ARCHITECTURE.md` |
| Rules are server-side | The app never re-implements them; it gates UI on `abilities` and shows server messages |
| No realtime channel (the web polls) | Push (FCM) + refresh on resume |
| Phone work is short and frequent | 14 pages get a purpose-built mobile flow, 29 a simplified one, 39 come from the generic engine, 18 stay on the web, 7 need a decision. → `MOBILE_FEATURE_MAPPING.md` |
| A few gaps surface only on mobile | Leave balance not readable by the employee, net pay computed in the browser, stale stage thresholds in reminders/home, push not configured on the server. → `MOBILE_API_REQUIREMENTS.md` |
| The visual identity is distinctive (glass over a warm gradient, pill controls, terracotta accent, IBM Plex Sans Arabic) | Tokens are extracted exactly; blur needs a performance budget on Android. → `DESIGN_SYSTEM.md`, `ASSETS_INVENTORY.md` |

## 5. Where documentation and code disagree **[V]**

| Topic | Documentation | Code |
|---|---|---|
| Size | 12 modules / 99 pages / 67 types | 13 / 107 / 70 |
| Authentication | "Sanctum (session cookie)" | also per-device bearer tokens for the app |
| Task stages | 8 (Backlog … Done) in `docs/mobile-api.md` | 3 (Not started / In progress / Completed) |
| Design / video stages | 7 | 4 |
| Leave submission (older copy of `mobile-api.md` next to the Flutter project) | `POST …/transition {status: 1}` | leave has no transitions → create or `PATCH` with `status: 1` (the repo's copy is corrected) |
| Upload limit | 10 MB | 200 MB on the live server |
| PM scoping | "PMs: their projects" | PMs see every project |
| Journal entries | "corrected with a reversing entry" | no reversing-entry feature; an approver can reopen and edit |
| OpenAPI | "every endpoint" | 32 of ~90 API operations |
| Some server code | — | still uses the old stage numbers (reminders, home requests, dashboard lists, Jira import) |

**Rule for this project:** the code is the contract; this folder is the mobile reference; the
README and `mobile-api.md` are background.

## 6. Document map

| # | Document | Read it for |
|---|---|---|
| 1 | `PROJECT_OVERVIEW.md` | this summary |
| 2 | `MODULES_AND_FEATURES.md` | the 13 modules, their pages, workflows, roles and rules |
| 3 | `CATALOG_ANALYSIS.md` | the catalog structure and how the app should consume it |
| 4 | `API_REFERENCE.md` | every endpoint, the error model, the route inventory |
| 5 | `AUTHENTICATION_AND_SECURITY.md` | sign-in flows, token lifecycle, security observations |
| 6 | `DATA_MODELS.md` | record shape, field types, envelopes, all 70 entities and 21 stage sets |
| 7 | `PERMISSIONS_AND_BUSINESS_RULES.md` | roles, access modes, approvals, company policies, what must stay server-side |
| 8 | `DESIGN_SYSTEM.md` | exact colours, type, components, motion, Flutter token mapping |
| 9 | `ASSETS_INVENTORY.md` | logos, fonts, icons, what is missing |
| 10 | `MOBILE_FEATURE_MAPPING.md` | all 107 pages classified, mobile interaction patterns |
| 11 | `FLUTTER_ARCHITECTURE.md` | proposed architecture, folder structure, trade-offs |
| 12 | `MOBILE_API_REQUIREMENTS.md` | prerequisites, defects and additive backend changes |
| 13 | `MIGRATION_ROADMAP.md` | phases, dependencies, risks |
| 14 | `OPEN_QUESTIONS.md` | decisions needed, assumptions, limitations |

## 7. How the discovery was done

- Read-only clone of the repository; every backend file relevant to records, permissions, auth,
  attendance and routing was read in full; the catalog was analysed by script; controllers, hooks,
  migrations, tests and the React client were inspected systematically.
- Live site: only public surfaces (app config, route existence, login page, response headers).
  **No sign-in was performed** — no test account was provided.
- Nothing was installed, built, migrated or modified. The only files written are in this folder,
  plus `STATUS.md`, `CLAUDE.md` and `.claude/` in the Flutter project root.
- Limitations are listed in `OPEN_QUESTIONS.md` §5.

## 8. Status

Phase 0 is complete pending review. **No implementation starts until the architecture and v1 scope
are approved** (`OPEN_QUESTIONS.md` §1).
