# Mobile API Requirements

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository.
> **Nothing in the backend was changed.** Every item below is a proposal for the backend owner.
>
> Legend — **[V]** verified in source or on the live site · **[I]** inferred · **[R]** recommendation ·
> **[?]** unresolved.

## 1. Bottom line

**No backend change is required to start building the mobile app.** Sign-in, session, catalog,
records, approvals, notifications, attendance, attachments and push registration are already
implemented for a bearer-token client and are covered by `tests/Feature/MobileApiTest.php`. **[V]**

What *is* needed falls into four groups, in order of urgency:

| Group | Nature | Blocks v1? |
|---|---|---|
| §2 Operational prerequisites | configuration and accounts, no code | **Yes** (for push, testing, store release) |
| §3 Defects that surface on phones | small backend fixes | Should be fixed before launch |
| §4 Gaps for a good mobile experience | small additive API changes, backward compatible | Some are P1 for specific features |
| §5 Nice-to-have | additive, can wait | No |

All proposals are **additive or corrective**: no existing route, payload field or web behaviour
changes shape, and cookie-session authentication for the web app is untouched.

## 2. Operational prerequisites (no code)

| # | Item | Evidence | Owner |
|---|---|---|---|
| O1 | **Enable push**: create the Firebase project, add Android and iOS apps, place the service-account JSON at `storage/app/private/firebase-service-account.json` (or set `FCM_CREDENTIALS`). The live server currently reports `push_enabled: false`. | live `GET /app/config`; `app/Erp/Push.php:17-22` | Backend / DevOps |
| O2 | **Queue worker must be running** in production — pushes and emails are queued jobs. | `app/Jobs/SendPush.php`; README §Production | DevOps |
| O3 | **A staging environment** (or agreed test data on production) and **one test account per role** that matters on mobile: developer, QA, PM, designer/motion, account manager, sales executive, sales manager, CEO, Super Admin. None was provided in Phase 0. | — | Product owner |
| O4 | **Final application identifiers** — the scaffold still uses `com.example.findogroup_erp_mobile`. Needed before Firebase setup. | `android/app/build.gradle.kts`, iOS project | Product owner |
| O5 | **Store listing URLs and version policy** set in *Settings → Mobile app* (`app_min_version`, `app_latest_version`, `app_android_url`, `app_ios_url`) — all empty today. | live `GET /app/config` → `app.*` null | Admin |
| O6 | **Apple/Google developer accounts**, signing keys, APNs key uploaded to Firebase. | — | Product owner |
| O7 | Decide the **attachment size limit** for mobile. The live limit is 204 800 KB (200 MB) in a single multipart request. | live `GET /app/config` | Product owner |

## 3. Defects that will be visible on phones

These exist today for the web app too; mobile makes them more noticeable because of push and the
home screen. Each is a small, isolated fix.

| # | Defect | Evidence | Effect on mobile | Proposed fix | Priority |
|---|---|---|---|---|---|
| D1 | **Stale stage thresholds** after tasks were reduced to 3 stages and design/video requests to 4 (`2026_11_24_000200_simple_work_statuses`). Overdue reminders still treat tasks as open while `status < 7`. | `routes/console.php:61` **[V]** | Completed tasks with a past due date keep generating a daily "Overdue" notification **and a push** **[I]** | Use the same thresholds as `app/Erp/Digest.php:15` (tasks < 2, creative/videos < 3) | **P1** |
| D2 | Same stale constants in the home and dashboard feeds. | `app/Erp/MyWork.php:14`; `DashboardController.php:73,82`; `app/Erp/Metrics.php:176,227` **[V]** | `GET /home?collection=requests` and dashboard "attention" lists include finished work **[I]** | Derive "open" from the catalog (last stage / approval.approve) in one helper | **P1** |
| D3 | Jira import maps statuses onto the old 0–7 scale and writes them directly. | `app/Erp/Import/JiraImport.php:28-40,164` **[V]** | A task can hold a status with no label; the app must render "unknown stage" defensively | Re-map to 0–2 | P2 |
| D4 | `docs/mobile-api.md` still documents 8 task stages / 7 creative stages and an outdated upload-type list. | `docs/mobile-api.md:136-143,200` **[V]** | Misleads client developers | Update the text; regenerate `openapi.json` (`php artisan erp:openapi`) | P2 |
| D5 | **Every signed-in account receives all system settings**, in the sign-in payload, `GET /me` and `GET /admin/settings` (no permission check): office coordinates, office IP ranges, penalty/reward amounts. | `AuthController.php:259`; `SystemController.php:60-63`; `Setting.php:11-43` **[V]** | Internal configuration stored on every phone | Send non-admins a whitelist (e.g. `company_name`, `currency`, `timezone`, `shift_start`, `late_grace_minutes`, `checkin_cutoff`, `office_radius_m`, `points_enabled`, `attachment_max_kb`); gate `GET /admin/settings` | P2 (security hygiene) |
| D6 | "Approval needed" notifications go to every member of an approver role, including people the four-eyes rule will refuse. | `app/Erp/Notifier.php:78-92` **[V]** | A push that opens a record with no Approve button | Reuse the `Approvals::queries` exclusion when choosing recipients | P3 |
| D7 | Many 403 responses have an empty `message`. | controllers using bare `abort(403)` / `abort_unless(…, 403)` **[V]** | The app needs its own fallback text | Add translated messages | P3 |
| D8 | Un-named `throttle:N,1` limits appear to share one per-user counter across routes (uploads 30/min, punch 20/min, …). | `routes/api.php`; standard Laravel behaviour **[I — not tested]** | A burst of uploads could make the next attendance punch answer 429 | Use named limiters per route group; **test first** | P2 |
| D10 | `abilities.edit` / `abilities.delete` are `true` on an own-access requester's **already decided** (e.g. rejected) request, although the server then refuses the edit (422) or delete (409). | `RecordService.php:175-177,394-396` vs `:592-594` **[V]** | Edit/Delete buttons that always fail | Fold the "already decided" check into `abilities`; until then the app hides them for own-access records whose status is neither 0 nor `approval.pending` | P2 |
| D11 | An employee without HR access cannot list their own attendance records through `/records/attendance` (403); only `/attendance/today`, `/attendance/points/{me}` and `GET /calendar?employee=<me>` return them. | `Permissions.php:119-144`; `WorkspaceController.php:115-148` **[V]** | "My attendance history" must use the calendar/points endpoints, not the generic list | None required — documented so the app uses the right endpoint | Info |
| D9 | `PATCH /ads/accounts/{id}` routes to a controller method that does not exist. | `routes/api.php:99`; `AdsController.php` **[V]** | None (web-only screen) — reported for completeness | Implement or remove | — |

## 4. Gaps for the mobile experience (additive)

| # | Gap | Evidence | Why it matters on mobile | Proposal (backward compatible) | Priority |
|---|---|---|---|---|---|
| G1 | **An employee cannot read their own leave balance.** The balance lives on `employees.leaveBalance`; `employees` belongs to the `hr` module and is not self-service, so roles without HR access (developer, QA, designer, sales…) cannot open their own employee record, and `/me` returns only `id, code, name, department`. | `Permissions.php:119-144`; `AuthController.php:238,251`; `LeaveHooks.php:95` **[V]** | The leave screen cannot show "days left" before submitting; the user only learns from a 422 | Add `leave_balance` (and optionally reserved/pending days) to `user.employee` in the session payload, or a small `GET /me/leave` | **P1** for the leave feature |
| G2 | **Net pay is not a server value.** The web client computes `base + allowances + reward − deductions − penalty` in the browser. | `resources/js/components/records/record-sheet.tsx:287-312`; `PayrollHooks.php` **[V]** | The app would have to duplicate a payroll formula — forbidden by the project rules | Add a read-only `net` to the payroll record extras in `RecordPresenter::extras()` | **P1** for payslips |
| G3 | **No image thumbnails.** Attachments are served only at full size. | `AttachmentController.php:57-102` **[V]** | Lists/galleries of photos download full files over mobile data | `GET /attachments/{id}?w=<px>` returning a cached resized image (images only) | P2 |
| G4 | **Uploads are single-request multipart** up to the configured limit; no resume. | `AttachmentController.php:27-38` **[V]** | Large videos fail on unstable networks | v1: client-side size guard + progress/cancel. Later: chunked/resumable upload | P3 |
| G5 | **No "changed since" filter and no cursor paging** on lists. | `RecordQuery.php:24-64` **[V]** | Offline cache refresh = refetch whole pages | `filter updated_since=<ISO>` on `GET /records/{type}` | P3 |
| G6 | **Marking a notification read needs its `lock_version`.** | `RecordValidator.php:71`; `RecordService.php:53-56` **[V]** | Awkward from a push tap (id only): the app must fetch first | `POST /notifications/{id}/read` (idempotent) | P3 |
| G7 | **Forced update is advisory only.** | `AppController.php:27-54` **[V]** | A modified/old client can keep calling the API | Optional middleware: `X-App-Version` below minimum → 426 | P3 |
| G8 | **No app-link association files** on the domain. | `public/` has no `.well-known` **[V]** | Email links (`…?record=type:id`) and reset links cannot open the app | Add `/.well-known/assetlinks.json` and `apple-app-site-association` as static files | P3 |
| G9 | **Presentation hints live in web code**, not the catalog: stage tones, module icons. | `resources/js/lib/catalog.ts:139-157`, `lib/icons.ts` **[V]** | The app must keep its own copy in sync | Optional: add `tone` per stage and `icon` per module to the catalog | P3 |
| G10 | **No server-side "open" definition per entity.** Clients hard-code which stages mean open/closed (the cause of D1/D2). | — **[I]** | Mobile presets ("my open tasks") would hard-code indexes too | Optional: `closed: [indexes]` on stage sets, or `filter open=1` | P2 |
| G11 | **Inbound inbox messages raise no notification** (no in-app row, no push). | `app/Erp/Messaging/InboundMessages.php`; notes on `Notifier` usage **[V]** | A mobile inbox would be silent until opened | Only if the inbox goes mobile: notify the conversation owner | With inbox phase |
| G12 | **Related lists, comments and approvals are capped, not paged** (25 / 100 / 200). | `RecordService.php:536-548,587-589`; `WorkspaceController.php:101-113` **[V]** | Rarely hit; long threads are cut silently | Paging parameters, or dedicated list calls | P3 |
| G13 | **Orphan uploads are never cleaned** (file uploaded, record never saved). | `AttachmentController.php`, no cleanup job found **[V]** | Mobile cancels uploads more often → storage growth | Scheduled prune of unlinked attachments older than N days | P3 |
| G14 | **OpenAPI covers 32 of ~90 API operations.** | `docs/openapi.json` **[V]** | Later phases (dashboards, inbox, attendance board, bookmarks) have no machine-readable contract | Extend the generator as those features are scheduled | With each phase |
| G15 | **Two timezones in play**: attendance uses the `timezone` setting; reminders, dashboards and notification dates use `APP_TIMEZONE`. | notes from `Discipline.php`, `routes/console.php`, `Metrics.php`, `Notifier.php` **[V]** | Harmless while both are `Africa/Cairo`; date bugs otherwise | Keep them equal; document it | Info |

## 5. Explicitly **not** required

| Item | Reason |
|---|---|
| OAuth / refresh tokens / a second auth system | Per-device Sanctum tokens with revocation already fit a first-party app |
| A separate "mobile API" or BFF | The API is uniform and already filtered per account |
| WebSockets | FCM push + refresh-on-resume is sufficient for v1 |
| Sending the catalog in a different shape | `GET /catalog` is already the right contract |
| Any change to cookie/CSRF handling | Mobile does not use it; web keeps working unchanged |

## 6. Backward-compatibility rules for whatever is approved **[R]**

1. Add fields and endpoints; never rename or remove existing ones.
2. Keep `auth:sanctum` accepting both the session cookie and bearer tokens on every route.
3. New response fields must be optional for the web client (it ignores unknown keys).
4. Cover each change with a feature test next to `tests/Feature/MobileApiTest.php`.
5. Regenerate `docs/openapi.json` after contract changes (`php artisan erp:openapi`).

## 7. Suggested order

1. **Before development starts:** O3, O4 (accounts, identifiers), decision on G1 and G2.
2. **During Phase 1–2:** O1, O2, O6 (push), D1, D2 (reminders/home correctness), D4 (docs).
3. **Before store release:** O5, D5, D8 (after testing), G1, G2.
4. **Later phases:** G3, G5, G6, G8, G10, G11, G14.

## 8. Unresolved

- Whether the backend owner accepts changes at all in this project's scope, and who implements
  them — every item above assumes "yes, by the ERP team".
- D8 is inferred from framework behaviour; it must be reproduced before it is treated as a defect.
- Whether there is a staging server. Only the production URL is known.
