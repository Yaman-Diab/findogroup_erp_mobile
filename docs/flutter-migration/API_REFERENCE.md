# API Reference

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. Every contract below
> was read from controller code, not from `docs/openapi.json` (which covers only 32 of the
> operations — see §17).
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.
> "Mobile" column: **Core** = needed for v1 · **Later** = useful after v1 · **No** = web/desktop only.

## 1. Conventions **[V]**

| Item | Value | Source |
|---|---|---|
| Base URL | `https://erpnew.findosystem.com/api/v1` | live `GET /app/config` → `api_base` |
| Format | JSON in/out, UTF-8 | — |
| Ids | 26-char ULID strings (personal access token ids are integers) | migrations |
| Dates | `YYYY-MM-DD`; times `HH:MM`; timestamps ISO 8601 with offset; `datetime` fields `YYYY-MM-DDTHH:MM` | `RecordPresenter.php:158-173` |
| Company timezone | setting `timezone`, default `Africa/Cairo` | `Setting.php:14` |
| Auth | `Authorization: Bearer <token>` (mobile) or session cookie + CSRF (web) | `routes/api.php:23-28` |
| Locale | `X-Locale: ar|en` → language of `message`/`errors`; falls back to the user's saved locale, then `ar` | `SetLocale.php` |
| Rate limit | 240/min per account on every authenticated route (named limiter `api`, keyed by user id), plus per-route `throttle:N,1` limits noted below. The per-route limits are **not** independent of each other — see §1.3 | `AppServiceProvider.php:33`, `routes/api.php:44` |
| Query strings | scalars only, except the maps `filter[...]` and `where[...]`; anything else → 422 | `ScalarQuery.php` |

**Empty maps arrive as `[]`. [V — PHP `json_encode` behaviour of the code paths cited]** The API
builds maps as PHP arrays, so an *empty* map is encoded as a JSON array: `refs: []`,
`permissions.<type>: []` (a type with no access), `meta: []`. Non-empty ones are objects. Every
map parser in the app must accept both `{}` and `[]`. (`user.preferences` is the one exception —
it is cast to an object, `AuthController.php:250`.)

### 1.1 Headers the mobile app sends

| Header | When | Value |
|---|---|---|
| `Accept` | always | `application/json` (without it, some guest errors render as redirects) |
| `Authorization` | after sign-in | `Bearer <token>` |
| `X-Locale` | always | `ar` or `en` |
| `X-App-Version` | `GET /app/config` | installed version, e.g. `1.0.0` |
| `Idempotency-Key` | `POST /attendance/punch` and `POST /inbox/threads/{conversation}/messages` | a UUID per user tap, reused on retries (≤ 64 chars) |
| `If-None-Match` | `GET /catalog` | the saved ETag |

No cookies and no CSRF token on mobile.

**`Idempotency-Key` is honoured by exactly two endpoints [V]** — the attendance punch
(`AttendanceController.php:128-132`) and the inbox reply (`InboxController.php:81-93`, §10.3). A
grep of `app/` and `routes/` finds no other reader of the header, so record creates, comments,
decisions and uploads are **not** deduplicated: a blind retry of `POST /records/{type}` can create
a duplicate. Stored responses are purged after 2 days (`routes/console.php:81`). On the inbox
endpoint a key longer than 64 characters is silently ignored (no error, no deduplication).

### 1.2 Error model **[V]**

Every error body is a JSON object with a `message` string; validation errors add `errors`. JSON
is rendered whenever the path is `api/*` or the request expects JSON (`bootstrap/app.php:34-36`).
The application defines only three custom renderers (the attachment redirect, `DriveException` →
503, the 429 body — `bootstrap/app.php:39-58`); every other body is Laravel's default JSON
rendering **[I]**.

`message` is normally translated to the request locale, with these exceptions a client must
handle:

- it can be **empty** — many permission checks are `abort_unless(…, 403)` with no text, which
  renders `{"message":""}` **[I]**; the same holds for bare `abort_unless(…, 404)` calls. The
  sections below say "empty message" where this applies. The app needs its own fallback text
  per status **[R]**;
- the framework's own messages are English regardless of `X-Locale`: `"Unauthenticated."`,
  `"Server Error"`, `"Service Unavailable"`, `"No query results for model […]"`,
  `"The route … could not be found."` **[I]**;
- the 429 text is produced before the locale middleware has run (see below).

| Status | Produced when | Body | App behaviour **[R]** |
|---|---|---|---|
| 401 | no/expired/revoked token | `{"message":"Unauthenticated."}` — framework default, not translated **[I]** | clear token, go to sign-in |
| 401 | suspended or soft-deleted account (`EnsureUserIsActive.php:15-23`) | `{"message":"Your account is not active."}` (translated) | clear token, go to sign-in, show the message |
| 403 | permission matrix, record scope, four-eyes rule, role-only endpoints | `{message}` — a real sentence from the records engine; **often `""`** from the special controllers (§6–§14) | show `message` or a local fallback; hide the action |
| 404 | record gone **or not visible to this account** → `{"message":"Record not found."}` (`RecordService.php:32`); unknown type / unmatched route → `"The route … could not be found."` **[I]**; `findOrFail` on a non-record model → `"No query results for model [App\\Models\\…] <id>"` **[I]**; `transition` on a type without stages; comments disabled | `{message}` (may be empty or English) | leave screen, refresh list; never show the raw model text |
| 409 | stale `lock_version`; concurrent transition/decision; record no longer pending; delete blocked by references, frozen record, own account | `{message}` e.g. `"Someone else changed this record. Reload it and try again."` | reload record, re-apply or inform |
| 413 | upload larger than the server's PHP `post_max_size` **[I]** | `{"message":"The POST data is too large."}` | "file too large" |
| 419 | CSRF token mismatch — **cookie/session clients only**; a Bearer client never receives it **[I]**. Also an explicit 419 in the browser-only Drive OAuth callback (`GoogleDriveController.php:56-58`) | `{"message":"CSRF token mismatch."}` | not applicable to mobile |
| 422 | validation and business rules | `{message, errors: {field: [msg…]}}`; `message` is the first error, suffixed `" (and N more errors)"` when there are several **[I]** | show under field; `message` otherwise |
| 422 | a few `abort(422, …)` guards in the ads and Google Drive controllers (§12, §13) | `{message}` **without `errors`** | show `message` |
| 429 | rate limit (§1.3) | `{"message":"Too many attempts. Try again in <n> seconds."}` + `Retry-After` (and `X-RateLimit-Limit` / `X-RateLimit-Remaining` **[I]**) — `bootstrap/app.php:51-58` | wait `Retry-After` seconds, then retry |
| 500 | unhandled exception | `{"message":"Server Error"}` when `APP_DEBUG=false` **[I]** | generic failure; do not retry writes blindly |
| 503 | Google Drive storage unavailable, file verification failed or file could not be saved (`DriveException`, `bootstrap/app.php:46-49`) | `{"message":"<Drive error text>"}` | "try again shortly" |
| 503 | maintenance mode | `{"message":"Service Unavailable"}` **[I]** | "try again shortly" |

One non-JSON case: `GET /api/v1/attachments/{id}` **without** a Bearer token and **without**
`Accept: application/json` is answered with a `302` to `/attachments/{id}` instead of a 401
(`bootstrap/app.php:39-45`). Always send both headers and the app never sees it.

The 429 text goes through the translator, but the throttle middleware runs before `SetLocale`
(the framework sorts throttling ahead of the route-group middleware), so the sentence is in the
server's default locale rather than `X-Locale` **[I]**. Use `Retry-After`, not the text.

The rule the React client applies, and that works for every row above: read `message`; if
`errors` exists show `errors[field][0]` (`resources/js/lib/api.ts:69-76`).

Note the deliberate ambiguity of 404: the scoped query simply does not find rows the user may not
see (`RecordService.php:25-33`), so "forbidden" and "missing" are indistinguishable for records.

```json
{ "message": "The end date must be on or after the start date.",
  "errors": { "end": ["The end date must be on or after the start date."] } }
```

Business-rule errors frequently use the pseudo-fields `status` (workflow/approval rules) and
`action` (attendance) as the error key — a form renderer must show errors whose key is not a
visible field as a banner.

### 1.3 Rate limits in detail

| Limiter | Applied to | Key |
|---|---|---|
| `throttle:api` — 240/min **[V]** (`AppServiceProvider.php:33`) | every route in the authenticated group (`routes/api.php:44`) | user id (IP when there is no user) |
| `throttle:10,1` **[V]** | `POST /auth/login`, `/auth/token`, `/auth/forgot-password`, `/auth/reset-password`; `PUT /admin/google-drive`; the web OAuth routes (§12.6, §13) | see below |
| `throttle:60,1` **[V]** | `GET /auth/csrf`, `GET /app/config`, `POST /attendance/adjustments`, ads `locations` / `targeting` / `languages` / `geocode` | see below |
| `throttle:30,1` **[V]** | `POST /me/push-devices`, `POST /attachments`, `POST /inbox/threads/{id}/messages`, `PATCH /ads/campaigns/{id}`, `POST /admin/users/{id}/invite` | see below |
| `throttle:20,1` **[V]** | `POST /attendance/punch`, `POST /ads/{platform}/campaigns`, `DELETE /ads/campaigns/{id}`, `POST /workflows/{id}/runs` | see below |
| `throttle:6,1` **[V]** | `POST /ads/{platform}/sync` | see below |
| `throttle:120,1` **[V]** | webhook `POST`s; the web file route `GET /attachments/{id}` | see below |

**The un-named `throttle:N,1` limits share one counter. [I — standard Laravel behaviour; the
framework source is not in the inspected clone (no `vendor/`) and nothing was executed.]** A named
limiter (`throttle:api`) has its own key, but the positional form `throttle:N,1` keys only on the
caller — the signed-in user id, or domain + IP for a guest — and **not** on the route or on `N`.
Each such route increments the same per-minute counter and compares it with its own `N`.
Consequences to design for:

- Signed-in: 20 uploads (`POST /attachments`, limit 30) inside one minute leave the counter at
  20, so the next `POST /attendance/punch` (limit 20) answers 429 although the user never punched.
  The same applies to push-device registration and inbox sends.
- Guest: `GET /app/config` (limit 60) and `POST /auth/token` (limit 10) share a counter **per
  IP address**. Ten config/CSRF/sign-in calls from one office NAT address within a minute make the
  next sign-in from that address answer 429.

**[R]** Call `GET /app/config` once per cold start (not on every resume), register the push token
once per sign-in / token refresh, upload attachments sequentially, and treat a 429 on the punch
as "wait `Retry-After` and retry with the **same** `Idempotency-Key`". Confirm the shared counter
against the staging server before relying on per-endpoint budgets **[?]**.

## 2. Authentication and account

Group limit: `throttle:10,1` on the four public auth routes — which, per §1.3, is in practice a
budget shared per IP with `GET /auth/csrf` and `GET /app/config` **[I]**. Details and flows:
`AUTHENTICATION_AND_SECURITY.md`.

| Method & path | Auth | Purpose | Mobile |
|---|---|---|---|
| `POST /auth/token` | public | mobile sign-in → bearer token | Core |
| `POST /auth/login` | public | web sign-in (session cookie) | No |
| `GET /auth/csrf` | public (60/min) | web CSRF token as JSON | No |
| `POST /auth/forgot-password` | public | send reset link (always 200) | Core |
| `POST /auth/reset-password` | public | set password from a reset/invitation token | Later |
| `POST /auth/logout` | bearer | end this device's token + push registration → 204 | Core |
| `GET /me` | bearer | session payload | Core |
| `PATCH /me/preferences` | bearer | locale, theme, preferences | Core |
| `PUT /me/password` | bearer | change password; signs other devices out → 204 | Core |
| `GET /me/devices` | bearer | signed-in devices | Core |
| `DELETE /me/devices/{id}` | bearer | sign one device out → 204 (404 if not yours) | Core |
| `POST /me/push-devices` | bearer (30/min) | register/refresh FCM token → 201 `{push_enabled}` | Core |
| `DELETE /me/push-devices` | bearer | stop pushes to this phone → 204 | Core |

### `POST /auth/token` (`AuthController.php:48-66`)

Request: `{ "email": string(email, ≤254), "password": string(≤200), "device_name": string(≤100) }`

`201`:
```jsonc
{ "token": "12|…", "token_type": "Bearer", "expires_at": "2027-03-01T17:04:41+02:00",
  "user": {…}, "permissions": {…}, "modules": […], "settings": {…} }
```
Errors: `422 errors.email` — bad credentials / suspended account / more than 5 failures for this
email+IP in 60 s; `422 errors.device_name`; `429`.

### `GET /auth/csrf` (closure, `routes/api.php:39-40`)

Public, `throttle:60,1`. `200 { "token": string | null }` — the web session's CSRF token (`null`
when the request carries no session); the SPA echoes it as `X-CSRF-TOKEN`
(`resources/js/lib/api.ts:21`) and refetches it once on a 419 (`api.ts:41-50`). A Bearer client
has no use for it. Mobile: **No**.

### `GET /me` (`AuthController.php:146-149`, payload `:236-261`)

`200 { user, permissions, modules, settings }`:

- `user`: `{ id, code, name, email, role, role_label, locale, theme, preferences, employee: {id, code, name, department} | null }`
- `permissions`: `{ <type>: { view|create|edit|delete|approve|export: "all"|"own" } }` — a missing
  action means "not allowed"; all 70 types are present as keys.
- `modules`: section keys for navigation.
- `settings`: every key of `Setting::DEFAULTS` (`app/Models/Setting.php:11-43`).

### `PATCH /me/preferences` (`:151-171`)

Body (all optional): `locale` `ar|en`; `theme` `light|dark|system`;
`preferences.homeCollection` `projects|tasks|approvals`; `preferences.sidebarCollapsed`,
`reducedMotion`, `notificationBadge`, `emailAlerts`, `emailDigest` (booleans).
Preferences are merged, not replaced. `200` → session payload.

### `PUT /me/password` (`:173-193`)

Body: `current_password`, `password` (min 10, letters + numbers), `password_confirmation`. `204`.

### `GET /me/devices` (`:69-87`)

`200 { data: [ { id:int, name, last_used_at, created_at, expires_at, current:bool } ] }` — only
unexpired tokens, most recently used first.

### `POST /me/push-devices` (`AppController.php:88-107`)

Body: `token` (≤512, the FCM registration token), `platform` `android|ios|web`,
`app_version?` (≤32). Upserts by token: a token moves to whoever registered it last. `201
{ push_enabled: bool }`. `DELETE /me/push-devices { token }` → 204.

## 3. App bootstrap

| Method & path | Auth | Purpose | Mobile |
|---|---|---|---|
| `GET /app/config` | public (60/min) | branding, server time, limits, forced update | Core |
| `GET /catalog` | bearer | permission-filtered catalog with ETag | Core |

### `GET /app/config` (`AppController.php:27-54`)

Header `X-App-Version` optional. `200` (live response, 2026-12-01):

```jsonc
{ "name": "FindoGroup ERP", "company": "FindoGroup",
  "logo": "https://…/brand/findo-logo.png", "mark": "https://…/brand/findo-mark.png",
  "locales": ["ar","en"], "default_locale": "ar",
  "currency": "EGP", "timezone": "Africa/Cairo",
  "server_time": "2026-12-01T17:04:41+02:00",
  "api_base": "https://…/api/v1",
  "push_enabled": false,
  "attachment_max_kb": 204800,
  "app": { "min_version": null, "latest_version": null, "update_required": false,
           "android_url": null, "ios_url": null } }
```

`update_required` = installed < `app_min_version` (`version_compare`). "Optional update" is for the
client to derive: installed < `latest_version`.

### `GET /catalog` (`AppController.php:61-85`)

`200 { version, currency, roles, stages, modules, entities, permissions }` with `ETag` and
`Cache-Control: private, no-cache`; `304` when `If-None-Match` matches. Entities and modules are
limited to what the account may view. Structure: `CATALOG_ANALYSIS.md`.

## 4. Generic records API — `/records/{type}`

`{type}` is constrained to the 70 catalog keys (`routes/api.php:134-135`); anything else is a 404
at the router. All routes: bearer auth, 240/min. Mobile: **Core**.

| Method & path | Purpose | Success |
|---|---|---|
| `GET /records/{type}` | list | 200 `{data, refs, meta}` |
| `POST /records/{type}` | create | 201 detail + `meta` |
| `GET /records/{type}/options` | picker options | 200 `{data}` |
| `GET /records/{type}/export` | CSV download | 200 `text/csv` stream |
| `GET /records/{type}/{id}` | detail | 200 detail |
| `PATCH /records/{type}/{id}` | update | 200 detail + `meta` |
| `DELETE /records/{type}/{id}` | soft delete | 204 |
| `POST /records/{type}/{id}/transition` | stage move | 200 detail |
| `POST /records/{type}/{id}/decision` | approve / reject | 200 detail |
| `POST /records/{type}/{id}/comments` | add comment | 201 `{data: Comment}` |
| `POST /notifications/read-all` | mark all notifications read | 204 |

### 4.1 List — `GET /records/{type}` (`RecordController.php:24-43`, `RecordQuery.php`)

Permission: `view` on the type (403 otherwise). Rows are always narrowed to what the account may
see (own-only access, role scoping) before any filter applies.

| Query param | Meaning |
|---|---|
| `q` (alias `search`) | free text, ≤ 120 chars, first 6 words, AND-ed. Each word matches `name`, `code`, any `text`/`email`/`phone`/`textarea` field, the **name or code of any referenced record**, or a status label (either language) |
| `status` | one index or a comma list: `status=1,2` |
| `priority` | index, only for types with a `priority` field |
| `from`, `to` | `YYYY-MM-DD` range on the `date` field, or `created_at` when the type has none |
| `mine` | truthy → `owner = me`, else `employee = me`, else `created_by = me` |
| `ids` | comma list, ≤ 200 |
| `filter[<fieldKey>]` | exact match on any non-file field; `me` = current employee id; `__null__` = empty |
| `sort` | `name`, `code`, `status`, `created_at` (default), `updated_at`, or any field key (refs sort by the referenced name; `items` by total) |
| `dir` | `asc`, otherwise descending |
| `page` | 1-based |
| `per_page` | 1…500, **default 10** |

Response: `{ data: [Record], refs, meta: { total, page, per_page, last_page } }`
(`DATA_MODELS.md` §4). Pagination is page/offset based; there is no cursor and no
"changed since" filter.

### 4.2 Detail — `GET /records/{type}/{id}` (`RecordService.php:525-600`)

Returns `{ data, refs, related, comments, activity, warnings, abilities }`:

- `related`: for each entity that references this record and that the user may view — up to 25
  briefs, with `more: true` when exactly 25 were returned (no pagination endpoint; use a filtered
  list call `GET /records/{other}?filter[<field>]=<id>` for the rest).
- `comments`: newest first, ≤ 100; `null` when the type has no comments.
- `activity`: the last 20 audit entries for the record: `{ id, action, actor, at, changes }`;
  `actor` is `"Name · Role label"` localised.
- `warnings`: advisory strings/objects from the entity's hooks (shape per hook — see
  `PERMISSIONS_AND_BUSINESS_RULES.md`).
- `abilities`: `{ edit, delete, approve, transitions: [int], comment }` — **the** source for which
  buttons to show.

### 4.3 Create — `POST /records/{type}` (`RecordController.php:52-62`, `RecordService.php:47-124`)

Body: `name` (required) + catalog field keys. `lock_version` is **prohibited**. `status` optional
(must be 0 for types with `transitions`). `201` → detail envelope plus `meta` (hook-specific
side-information, e.g. account/invitation data when an employee is created with `account_role`).

Server behaviour worth knowing:

- Self-service (`own` access on a type with an `employee` field, or developers/QA filing
  timesheets): `employee` is **forced to the caller's employee**; without a linked employee → 422.
- Attachments: only ids the caller uploaded and has not yet attached (or already on this record)
  are accepted; otherwise 422 "Upload the attachment again."
- The code (`PREFIX-00001`) is assigned by the server.
- Creating a record directly in its `pending` stage notifies approvers.

### 4.4 Update — `PATCH /records/{type}/{id}`

Body: only changed keys + **`lock_version` (required, integer ≥ 1)**. `200` → detail + `meta`.

- Stale `lock_version` → **409** "Someone else changed this record. Reload it and try again."
- `files` fields are **full replacement lists**: an id left out is detached and its file deleted.
  `items` likewise replaces all lines.
- `status` through PATCH: allowed only along `transitions` (when defined) and never into an
  approve/reject stage (422 "Use Approve or Reject to decide this request.") — Super Admin excepted.
- Own-access users cannot edit a request once it left draft/pending (422 on `status`).
- Frozen (approved, `lockOnApproval`) records: any field change → 422 on that field; only an
  approver may set `status` back to pending.
- `notifications`: only `status` and `lock_version` are honoured.

### 4.5 Delete — `DELETE /records/{type}/{id}` → 204

Soft delete. 403 without permission; 409 when: deleting your own user account; an own-access
request already decided; a frozen record; or the record is referenced by live rows (message lists
the referencing entity labels).

### 4.6 Transition — `POST /records/{type}/{id}/transition`

Body `{ "status": int ≥ 0 }`. Requires **`edit = all`** (own-access users get 403). 404 for types
without `transitions`; 422 for a move not in `transitions[current]`; 409 if the status changed
underneath. A move out of `pending` into approve/reject is routed to the decision logic
(same permission and four-eyes checks). Returns the detail envelope.

Applies to 7 types only: `tasks`, `leads`, `deals`, `changes`, `tickets`, `creative`, `videos`.

### 4.7 Decision — `POST /records/{type}/{id}/decision`

Body `{ "decision": "approve"|"reject", "note"?: string ≤ 1000 }`. 404 for types without
`approval`; 403 without `approve = all` or when the four-eyes rule excludes the caller
("You cannot approve your own request."); 409 when the record is not (or no longer) pending.
Notifies requester, subject employee and owner. Returns the detail envelope.

### 4.8 Comment — `POST /records/{type}/{id}/comments`

Body `{ "body": string ≤ 2000 }`. 404 when the type has no comments. `201 { data: { id, body,
user: {id, name}, created_at } }`. Notifies the record owner. There is no edit/delete endpoint for
comments.

### 4.9 Picker options — `GET /records/{type}/options` (`RecordController.php:146-177`)

Allowed when the user can view the type **or** can create/edit any entity that references it
(so a developer can pick a project without browsing projects). `payroll` is always 403.

| Query | Meaning |
|---|---|
| `q` / `search` | same search as lists |
| `ids` | comma list ≤ 100 (resolve labels for known ids) |
| `status` | comma list of stage indexes (catalog `pickStatus`) |
| `where[<refFieldKey>]=<id>` | dependent picker (catalog `filterBy`) |

`200 { data: [ { id, code, name, status } ] }` — ordered by name, **max 50**, no pagination: the
picker must be search-as-you-type.

### 4.10 CSV export — `GET /records/{type}/export`

Needs `export` permission. Same filters and sort as the list; streams UTF-8 CSV with BOM,
localised headers, formula-injection-safe cells, filename `findo-<type>-<Ymd-His>.csv`; audited.
Mobile: **Later** (share-sheet export) or **No**.

### 4.11 Notifications are records

`GET /records/notifications?status=0&sort=created_at` — unread; each has `target_type`,
`target_id`, `read_at`. Mark one read: `PATCH /records/notifications/{id} { "status": 1,
"lock_version": n }`. All: `POST /notifications/read-all` → 204. Access is always `own`.

## 5. Attendance (`AttendanceController.php`)

| Method & path | Purpose | Mobile |
|---|---|---|
| `GET /attendance/today` | my shift state and the rules in force | Core |
| `POST /attendance/punch` (20/min) | check in / out | Core |
| `GET /attendance/board` | who is in today (HR) | Later |
| `GET /attendance/points/{employee}` | one employee's month of points — §8.2 | Core |
| `GET /attendance/points` | the team's month of points (HR) — §8.1 | Later |
| `POST /attendance/adjustments` (60/min), `DELETE /attendance/adjustments/{id}` | manual point changes (HR) — §8.3, §8.4 | Later |

The points endpoints live in a different controller (`DisciplineController.php`) and are
specified in §8. There is no push or socket for attendance: the web board refetches
`GET /attendance/board` every 60 s.

### `GET /attendance/today[?employee=<id>]`

```jsonc
{ "employee": Brief,
  "record": Record<attendance> | null,     // today's row, or yesterday's still-open overnight shift
  "on_leave": bool,
  "shift_start": "09:00", "late_after": "09:15",
  "cutoff": "HH:MM" | null,                // self check-in closes at this time
  "network_ok": true | false | null,       // null = no office-network restriction
  "geofence": { "radius": 150 } | null,    // set → send lat/lng with the punch
  "points_enabled": bool,
  "server_time": "…+02:00", "timezone": "Africa/Cairo" }
```
422 `errors.employee` when the account has no linked/active employee; 403 when asking for someone
else without `attendance view = all`.

### `POST /attendance/punch`

Headers: `Idempotency-Key` (recommended). Body:
`{ "action": "in"|"out", "employee"?: ULID, "lat"?: -90…90, "lng"?: -180…180, "accuracy"?: ≥0 }`.

`200 { data: Record<attendance> }` (the same body is replayed for a repeated key + action + user).

Rules, all server-side — time is **server time in the company timezone**:

| Condition | Result |
|---|---|
| Self punch, office network configured and caller on it | allowed (distance stored if a point was sent) |
| Self punch, geofence configured, no point sent | 422 `action`: allow location access |
| Self punch, farther than `radius + min(50, accuracy)` m | 422 `action`: "You are N m from the office…" |
| Self punch, network configured, no geofence, off network | 422 `action`: office network only |
| Self check-in after `cutoff` | 422 `action`: check-in closed, ask HR |
| Check-in while on approved leave | 422 `action` |
| Already checked in today | 422 `action` |
| Check-out with no open shift | 422 `action` |
| Punching for another employee | needs `attendance edit = all` (403 otherwise); place and cut-off rules are skipped |

Late = check-in time after `late_after`. Only the **distance** in metres is stored, never the
coordinates.

### `GET /attendance/board[?date=YYYY-MM-DD]`

Requires `attendance view = all`. `200 { date, weekend, holiday, late_after, cutoff,
counts: {present, late, leave, absent, off, total}, rows: [ { employee: {id, code, name},
department, state: present|late|leave|off|pending|absent, record, check_in, check_out, distance } ] }`.

## 6. Workspace (`WorkspaceController.php`)

All seven routes: bearer auth (`auth:sanctum` + `active`), 240/min, no extra throttle. Common
errors on every one: 401 (§1.2), 429, and 422 from `ScalarQuery` when a query parameter is an
array. None of them writes an audit entry.

| Method & path | Purpose | Mobile |
|---|---|---|
| `GET /home` | personal desk: recommended items, bookmarks, pending count | Core |
| `GET /counts` | badge numbers (unread notifications, approvals) | Core |
| `GET /search` | global search by name / code | Core |
| `GET /approvals` | everything waiting for my decision | Core |
| `GET /calendar` | calendar events, or one employee's attendance in a range | Later |
| `POST /bookmarks/toggle` | save / unsave a record | Later |
| `POST /assistant` | keyword "assistant" (not an LLM) | Later |

**Shapes used in §6–§11 [V]** (`app/Erp/RecordPresenter.php`, `app/Erp/Approvals.php`):

```jsonc
Brief        = { "type": string, "id": ULID, "code": string, "name": string, "status": int,
                 "date": "YYYY-MM-DD" | null }           // date = the record's `due`, else its `date`, else null
ApprovalRow  = Brief + { "updated_at": ISO8601 | null,
                         "amount": float | null,         // the type's `amount` field; `total` for proposals; else null
                         "requester": userId | null }    // created_by
Collection   = { "data": Record[], "refs": Refs }        // NO `meta` — pagination meta exists only on GET /records/{type}
Refs         = { "<type>": { "<id>": { id, code, name, status:int, deleted:bool } } }   // [] when empty (§1)
```

`Record`, `Refs` and `Attachment` are specified in `DATA_MODELS.md`.

### 6.1 `GET /home` (`WorkspaceController.php:20-53`)

- **Permission:** none at the endpoint; each part is filtered with
  `Permissions::can($user, 'view', <type>)`.
- **Query:** `collection` — free string, **not validated**; default
  `$user->preferences['homeCollection'] ?? 'projects'`.
- **Web caller:** home desk, `resources/js/features/dashboard/home-desk.tsx:49`.

`200`:

```jsonc
{ "collection": string,          // echoes the requested value verbatim, even an unknown one
  "recommended": [ … ],          // ≤ 3, shape depends on `collection` — table below
  "bookmarks": Brief[],          // my latest 12 bookmarks, minus types I may not view and rows no longer visible
  "pending": int }               // same number as counts.approvals
```

| `collection` | `recommended` contains | Element shape |
|---|---|---|
| `approvals` | the first 3 of `Approvals::pending($user, 3)` — newest `updated_at` first | `ApprovalRow` |
| `requests` | my open design / video requests (`creative`, `videos` where `owner = my employee`), soonest due first (`app/Erp/MyWork.php:20-37`) | `Brief` |
| `tasks` | if `can(view, tasks)`: the 3 most recently updated tasks with `owner = my employee` and `status != 2`; otherwise `[]` | `Brief + { "subtitle": string \| null }` |
| anything else (incl. `projects`, the default) | if `can(view, projects)`: the 3 most recently updated projects visible to me; otherwise `[]` | `Brief + { "subtitle": string \| null }` |

`subtitle` = the client's name when the row has a client, else the owner employee's name, else
`null` (`:184-198`).

Notes: `PATCH /me/preferences` only stores `projects|tasks|approvals` (§2), so `requests` is
reached only by passing the query parameter. `collection=requests` still filters on the obsolete
stage constant `status != 6`, so completed requests are **not** excluded (§19). An account without
a linked employee gets `[]` for `tasks` and `requests`.

Errors: only the common ones. Side effects: none.

### 6.2 `GET /counts` (`:151-159`)

- **Permission:** none; both numbers are computed for the caller only.
- **Parameters:** none.
- `200 { "notifications": int, "approvals": int }` — `notifications` = my notifications with
  `status = 0` (unread); `approvals` = pending records I am allowed to decide (four-eyes filters
  applied, `app/Erp/Approvals.php:41-72`).
- **Web caller:** top bar, polled every 60 s while the tab is visible
  (`resources/js/components/layout/topbar.tsx:29-31`).
- **[R]** Mobile: call on app resume, after a push arrives, and on a 60 s timer while the app is
  in the foreground. It is the cheapest badge source (COUNT queries only, no rows loaded).

### 6.3 `GET /search` (`:67-75`, `find()` `:162-182`)

- **Permission:** none at the endpoint; only entities with `can(view, <type>)` are searched,
  through the same row scoping as lists. The `audit` entity is always skipped.
- **Query:** `q` — trimmed. Fewer than 2 characters → `200 { "data": [] }` (not an error).
- `200 { "data": Brief[] }` — **at most 24**, no pagination.
- **Behaviour:** `name LIKE %q%` or `code LIKE %q%` only (not the full-text rules of the list
  `q`), 5 most recently updated rows per entity, entities visited in catalog order, stopping as
  soon as 24 rows are collected — so entities late in the catalog can be starved by a broad term.
- **Web caller:** command palette, `resources/js/components/layout/command-palette.tsx:30`.
- **[R]** Debounce (≥ 300 ms) and require 2 characters client-side. For a search inside one
  entity use `GET /records/{type}?q=` instead (richer matching, paginated).

### 6.4 `GET /approvals` (`:101-113`)

- **Permission:** implicit — a type contributes rows only when
  `Permissions::access($user, 'approve', $type) === 'all'` and the entity has an `approval`
  block; rows the four-eyes rule forbids the caller to decide are filtered out
  (`app/Erp/Approvals.php:41-72`). A user with no approval right simply gets `{ "data": [] }`.
- **Parameters:** none. No filter, no pagination.
- `200 { "data": [ ApprovalRow + { "requester_name": string | null } ] }` — up to **200**,
  newest `updated_at` first. `requester_name` resolves soft-deleted users too.
- The decision itself is `POST /records/{type}/{id}/decision` (§4.7); the row's `type` + `id`
  address it. Fetch `GET /records/{type}/{id}` first when the screen needs `abilities.approve`.
- **Web caller:** `resources/js/features/workspace/approvals-page.tsx:39`.

### 6.5 `GET /calendar` (`:115-148`)

- **Query (validated):** `from` `required|date_format:Y-m-d`; `to`
  `required|date_format:Y-m-d|after_or_equal:from`; `scope` `nullable|in:home,marketing,comms,projects`;
  `employee` `nullable|string|size:26`.
- **Two modes, two response shapes:**

| Mode | Permission | `200` |
|---|---|---|
| with `employee` | `abort_unless($mode === 'all' \|\| $self, 403)` where `$mode = Permissions::access($user, 'view', 'attendance')` and `$self` = the id is my own employee id — **403 with empty message** | `{ "type": "attendance", "data": Record<attendance>[] }` — that employee's attendance rows in the range, by date. **No `refs` key.** |
| without `employee` | `abort_unless(Permissions::can($user, 'view', 'calendar'), 403)` — **empty message** | `{ "type": "calendar", "data": Record<calendar>[], "refs": Refs }` — by date then time, **max 1000** |

- Calendar record fields: `category, owner, project, date, time, notes` (+ base keys).
  Attendance record fields: `employee, date, checkIn, checkOut, notes` (+ base keys).
- `scope=marketing` keeps events whose `category` contains "Content" / "محتوى";
  `scope=comms` keeps "Meeting" / "Follow" / "اجتماع" / "متابعة"; `home` and `projects` do not
  filter.
- While record scoping is on, calendar events are personal for non-super users: only those the
  caller created or owns (`app/Erp/Permissions.php:238-246`).
- Errors: 422 on `from` / `to` / `scope` / `employee`; 403 as above.
- **Web caller:** `resources/js/features/workspace/calendar-page.tsx:102` (never sends
  `employee`).
- **[R]** Mobile: request one month (plus the visible leading/trailing days) at a time. The
  `employee` mode is a convenient "my attendance history" source for the attendance screen.

### 6.6 `POST /bookmarks/toggle` (`:55-65`)

- **Body:** `type` `required|string`; `id` `required|string|size:26`.
- **Permission:** `abort_unless(Catalog::has($data['type']), 404)` then
  `RecordService::find(type, id, user)` — 403 when the caller may not view the type, 404 when
  the record is not visible.
- `200 { "saved": bool }` — `true` = bookmark created, `false` = bookmark removed.
- Errors: 422 (`type`, `id`); 404 (empty message for an unknown type; "Record not found."
  otherwise); 403.
- Side effects: inserts or deletes one `bookmarks` row (`user_id, type, record_id`). Not
  idempotent — two identical calls cancel out — so do **not** auto-retry it.
- There is no "list my bookmarks" endpoint other than `GET /home` (latest 12), and the record
  detail does not say whether a record is bookmarked — the client derives that from `home.bookmarks`.
- **Web caller:** record sheet, `resources/js/components/records/record-sheet.tsx:119`.

### 6.7 `POST /assistant` (`:78-99`)

- **What it is:** a keyword search wearing an assistant's clothes — no LLM, no conversation
  state, no streaming.
- **Body:** `query` `required|string|max:200`.
- **Behaviour:** splits the query on whitespace, keeps words longer than 2 characters (falls back
  to the whole string), runs the §6.3 search per word until 4 distinct records are found.
- `200 { "reply": { "ar": string, "en": string }, "records": Brief[] }` — `records` ≤ 4;
  `reply` is one of two fixed bilingual sentences ("Here are the matching records…" / "No
  matching records…"). Pick the language client-side.
- Errors: 422 `query`. Side effects: none.
- **Web caller:** home desk, `resources/js/features/dashboard/home-desk.tsx:213`.
- Mobile: **Later** — trivial to call, but it adds nothing over `GET /search`.

## 7. Attachments (`AttachmentController.php`, `app/Erp/Drive/AttachmentStorage.php`)

| Method & path | Auth / limit | Purpose | Mobile |
|---|---|---|---|
| `POST /api/v1/attachments` | bearer, 240/min + `throttle:30,1` | upload one file | Core |
| `GET /api/v1/attachments/{id}` | bearer, 240/min | download / stream | Core |
| `GET /attachments/{id}` (web route, **no `/api/v1` prefix**) | `auth:sanctum` + `active` + `throttle:120,1`; id must match `[0-9a-z]{26}` | the same controller method; **this is the URL every `Attachment.url` contains** | Core |

There is **no** `DELETE`, no `PATCH`/rename, no bulk-upload, no thumbnail or resize endpoint, and
no signed/temporary URL **[V — `routes/api.php:129-131`, `routes/web.php:19-22`]**.

```jsonc
Attachment = { "id": string(26, lowercase ULID), "name": string, "size": int /* bytes */, "mime": string,
               "url": "<APP_URL>/attachments/<id>", "image": bool,
               "kind": "image" | "audio" | "video" | "file", "created_at": ISO8601 | null }
```
`kind` (`app/Models/Attachment.php:29-48`): `image/*` → `image`; `audio/*` → `audio`; `video/*` →
`video`, except a name starting with `voice-note` → `audio`; anything else → `file`.

### 7.1 `POST /attachments` (`:27-38`)

- **Permission:** any signed-in active account. There is no per-entity check at upload time; the
  check happens when the id is attached to a record.
- **Request:** `multipart/form-data` with a single part named **`file`**.
- **Validation:** `['required', 'file', 'max:<attachment_max_kb>', 'mimes:<list>']`
  - **Size limit** = the admin setting `attachment_max_kb` (code default 10240 KB; admin-settable
    256–512000, `SystemController.php:101`). The live value is published without sign-in as
    `GET /app/config → attachment_max_kb` (204800 on the live server on 2026-12-01, §3) — read it
    from there, never hard-code it. The web server's own PHP upload limits apply on top (413,
    §1.2) **[I]**.
  - **Allowed types** — checked on the file **content**, not on the name (`:24-25`):
    `pdf, png, jpg, jpeg, webp, gif, heic, heif, txt, csv, doc, docx, xls, xlsx, ppt, pptx, zip,
    mp4, m4v, mov, qt, webm, weba, mkv, 3gp, mp3, mpga, m4a, mp4a, aac, wav, ogg, oga, opus`.
- **Stored mime** (`mediaType()`, `:44-55`): `application/mp4` becomes `audio/mp4` when the
  client file name starts with `voice-note` or ends with `.m4a`, otherwise `video/mp4`; a
  `voice-note*` / `.m4a` file detected as `video/webm|mp4|ogg` is stored as `audio/…`.
- **Storage** (`AttachmentStorage::store`, `:17-42`): if the Google Drive connection has
  `uploads_enabled`, the file goes to Drive (SHA-256 and MD5 recorded); otherwise to the private
  local disk under `attachments/YYYY/MM/<id>.<ext>`. The name is truncated to 200 characters.
- **`201 { "data": Attachment }`**
- **Errors:** 422 `errors.file` (missing, too large, type not allowed); 413 **[I]**; 429; 503
  with a Drive message such as "The file could not be saved. Please retry.".
- **Side effects:** an `attachments` row that is **unlinked** (`attachable_*` null) until a
  record is saved with its id in a `file` / `files` field. No audit entry. No cleanup job for
  uploads that are never linked was found.
- **Web callers:** `resources/js/lib/api.ts:226-234`, used by
  `components/records/inputs.tsx:167`, `components/records/attachments-input.tsx:98`,
  `features/workspace/bulk-files.tsx:65`.

### 7.2 Attaching, replacing and removing

- Put the returned `id` into the record's `file` field (single) or `files` field (list, **max 20
  ids** — `RecordValidator.php:91`) in `POST` / `PATCH /records/{type}` (§4.3, §4.4).
- Only the **uploader** may attach a fresh upload, and only while it is unlinked or already on
  that same record (`RecordService.php:302-318`); otherwise 422 "Upload the attachment again."
- **Removal = saving the record without the id.** `files` is a full-replacement list: every id
  left out is detached and its file deleted from disk, or a `TrashDriveFile` job is queued for a
  Drive file (`RecordService::syncAttachments`, `RecordService.php:345-373`). There is no undo.
- **"Bulk upload"** on the web is a client loop, not an endpoint: one `POST /attachments` per
  file, then one `POST /records/files { name, attachment: <id>, project?, folder?, owner? }` per
  file (`resources/js/features/workspace/bulk-files.tsx:58-84`).

### 7.3 `GET /api/v1/attachments/{id}` and `GET /attachments/{id}` (`:57-102`)

- **Bearer works on both routes [V]** — both use `auth:sanctum`; the route comment reads "with
  the session cookie or the app's token" (`routes/web.php:17-18`).
- **Authorisation** (`:59-67`):
  - linked attachment → `abort_unless(Catalog::has($type), 404)`, then
    `RecordService::find($type, $attachment->attachable_id, $user)` — **403** if the caller may
    not view that entity type, **404** if the owning record is not visible to them (row scoping
    or deleted);
  - unlinked attachment → `abort_unless($attachment->uploaded_by === $user->id, 404)` — only its
    uploader;
  - unknown id → 404 (`findOrFail`).
- **Response:** the file bytes themselves, always proxied by the application — never a redirect
  to Google Drive.
  - Headers: `Content-Type: <stored mime>`, `X-Content-Type-Options: nosniff`,
    `Cache-Control: private, max-age=600`.
  - `Content-Disposition`: `inline` for images (except SVG), PDF, video and audio; `attachment`
    (with the original name) for everything else.
  - **Range / seeking:** video and audio on the local disk, and **every** Google-Drive-backed
    file, are sent as a file response, which answers HTTP `Range` requests (`:74-95`). Other
    local files are streamed from the storage layer; do not rely on `Range` there **[I]**.
  - **Google-Drive-backed files** are first downloaded by the server to a private temporary
    file, SHA-256-verified, sent, then deleted (`AttachmentStorage::localPath`, `:45-95`); a
    migrated file falls back to its retained local original. Expect a slower first byte on large
    files **[I]**.
- **Errors:** 401 (or the 302 described in §1.2 for a header-less browser GET on the API route;
  on the web route a guest that does not ask for JSON is redirected to `/login` **[I]**); 403;
  404; 429 (120/min on the web route, counted in the shared counter of §1.3 **[I]**);
  **503 `{ "message": … }` when Drive is unreachable or verification fails**.
- **Web callers:** every image, player and download link built from `Attachment.url`.

### 7.4 Guidance for the mobile client **[R]**

1. **Before upload:** compare the file size with `attachment_max_kb × 1024` from `/app/config`
   and show the limit to the user; do not wait for the 422. Compress camera photos client-side.
2. **Type:** the server sniffs content, so a renamed file does not pass. Offer only the listed
   families (images incl. HEIC, PDF, office files, zip, common video and audio).
3. **Voice notes:** record AAC in an MP4 container and name the file `voice-note-<timestamp>.m4a`,
   so it is stored as `audio/mp4` and comes back with `kind: "audio"`.
4. **Upload one file at a time**, with a progress indicator and a long send timeout. 30 uploads
   per minute is the ceiling, and those calls also count against the punch limit (§1.3).
5. **Retry policy:** an upload is not idempotent — a retry after a timeout can leave an orphaned
   unlinked file on the server, which is harmless (invisible to everyone but the uploader) but is
   never cleaned up. Retry 503 and network failures with back-off; never retry 422.
6. **Save the record right after the uploads.** Until then the files belong to nobody. When
   editing, always send the **complete** list of ids to keep — an omitted id is deleted for good.
7. **Download with the header.** Use `Attachment.url` as given, add
   `Authorization: Bearer <token>` and `Accept: application/json`. A plain image widget or an
   external browser/viewer given the bare URL will fail (401 / redirect to `/login`). Send the
   token only when the URL's origin equals the configured API origin.
8. **Images:** load through an HTTP client / image cache that accepts headers; cache on disk
   keyed by attachment id (the bytes of an id never change). There are no thumbnails, so list
   screens should show an icon from `kind` and load the image lazily.
9. **Video / audio:** hand the URL plus headers to the player; seeking works through `Range`.
   For a player that cannot send headers, download to a temporary file first.
10. **Other files:** download fully to app storage, then open with the platform viewer / share
    sheet. Treat 503 as "storage temporarily unavailable — try again", 404 as "file removed or
    no longer visible".

## 8. Attendance points (`DisciplineController.php`, `app/Erp/Discipline.php`)

| Method & path | Limit | Who | Mobile |
|---|---|---|---|
| `GET /attendance/points` | 240/min | `attendance view = all` | Later |
| `GET /attendance/points/{employee}` | 240/min | self, or `attendance view = all` | Core |
| `POST /attendance/adjustments` | + `throttle:60,1` | `attendance edit = all`, never on yourself | Later |
| `DELETE /attendance/adjustments/{id}` | 240/min | same | Later |

**Shared shapes [V]:**

```jsonc
Rules = { "enabled": bool, "shift_start": "HH:MM", "late_after": "HH:MM", "cutoff": "HH:MM" | null,
          "late_penalty": float, "absence_mode": "day" | "fixed", "absence_penalty": float,
          "cap_days": int, "reward_target": int, "reward_amount": float, "reward_clean_only": bool,
          "hours_per_day": float, "geofence": { "radius": int } | null,
          "weekend": int[] /* 0 = Sunday … 6 = Saturday */, "from": "YYYY-MM-DD" }      // Discipline.php:50-72

Day   = { "date": "YYYY-MM-DD", "dow": int, "working": bool, "holiday": bool, "today": bool }   // :185-204

Row   = { "employee": { id, code, name, department },
          "days": [ { "date", "state", "in"?: "HH:MM", "out"?: "HH:MM", "distance"?: int,
                      "record"?: attendanceRecordId, "reason"?: string } ],     // keys with null values are OMITTED
          "totals": { green, red, black, excused, leave, off, pending, bonus, points, workdays, target },  // ints
          "money": Money }                                                                    // :302-307

Money = { "enabled": false, "day_wage": float | null }                                         // points switched off
      | { "enabled": true, "day_wage", "late", "absence", "gross", "cap": float | null, "capped": bool,
          "penalty", "reward", "reward_status": "off" | "earned" | "lost" | "open", "missing_wage": bool }
      | { "enabled": bool, "reward_status": string | null }                                    // viewer may not see pay
```

`state` ∈ `green | red | black | excused | leave | off | pending | future | none`
(`Discipline.php:28-45, 272-281`). "Sees pay" =
`$user->isSuper() || Permissions::access($user, 'view', 'payroll') === 'all'`
(`DisciplineController.php:200-203`).

### 8.1 `GET /attendance/points` (`:26-64`)

- **Permission:** `abort_unless(Permissions::access($user, 'view', 'attendance') === 'all', 403)`
  — empty message.
- **Query:** `month` `sometimes|date_format:Y-m` (default: the current month in the company
  timezone).
- `200`:

```jsonc
{ "month": "YYYY-MM", "from": "YYYY-MM-DD", "to": "YYYY-MM-DD", "rules": Rules,
  "money": bool,                 // the viewer sees pay
  "can_adjust": bool,            // access(edit, attendance) === 'all'
  "days": Day[],
  "rows": Row[],                 // every active employee (status 0), by name — no pagination
  "totals": { "green": int, "red": int, "black": int,
              "penalty"?: float, "reward"?: float,      // both omitted when `money` is false
              "earned": int, "missing_wage": int, "employees": int } }
```
  `totals.green` is the sum of the rows' `totals.points` (not of their `totals.green`) — `:37`.
- Errors: 403; 422 `month`.
- **Web caller:** `resources/js/features/hr/discipline.tsx:425`.

### 8.2 `GET /attendance/points/{employee}` (`:67-100`)

- **Permission:** `abort_unless($self || Permissions::access($user, 'view', 'attendance') === 'all', 403, __('You can only see your own attendance.'))`
  where `$self` = `{employee}` equals the caller's own employee id.
- **Path:** `employee` — employee ULID (take it from `GET /me → user.employee.id`). Unknown id →
  404 with the framework's model message **[I]**. An account with no linked employee cannot use
  the self path.
- **Query:** `month` as in §8.1.
- `200`:

```jsonc
{ "month", "from", "to", "rules": Rules,
  "money": bool,                 // self, or the viewer sees pay
  "can_adjust": bool,            // not self AND access(edit, attendance) === 'all'
  "days": Day[], "row": Row,
  "adjustments": [ { "id": string, "date": "YYYY-MM-DD", "action": string, "reason": string,
                     "by": string | null, "at": ISO8601 | null } ] }   // newest first, within the month
```
  When the viewer is neither the employee nor allowed to see pay, `row.money` is reduced to
  `{ enabled, reward_status }`.
- Errors: 403 (with message); 404; 422 `month`.
- **Web caller:** `resources/js/features/hr/discipline.tsx:357`. Also the one points endpoint
  described for app developers in `docs/mobile-api.md` and present in `docs/openapi.json`.
- **[R]** This is the employee's own monthly screen: render `days` as a calendar coloured by
  `row.days[].state`, show `row.totals` and, when `money` is true, `row.money`. When
  `rules.enabled` is false the feature is switched off — hide the amounts.

### 8.3 `POST /attendance/adjustments` (`:103-134`)

- **Permission:** `abort_unless(Permissions::access($user, 'edit', 'attendance') === 'all', 403)`
  — empty message.
- **Body:** `employee` `required|string|size:26`; `date` `required|date_format:Y-m-d`;
  `action` `required|in:green,red,black,excused,plus,minus`; `reason`
  `required|string|min:3|max:500`.
- **`200 { "data": { "id": string } }`** — note 200, not 201.
- **Errors:** 422 `employee` "The employee is not active."; **403** "You cannot change your own
  attendance points."; 422 `date` — future date / before the employee started / before points
  start counting / payroll for that day already approved (`guard()`, `:165-182`); 429.
- **Side effects:** an `attendance_adjustments` row; audit `points-<action>` in module `hr`; an
  in-app notification (priority 2, target = that day's `attendance` record when one exists) to
  the employee, which also triggers a push.
- Not idempotent: a retry adds a second adjustment. **Web caller:** `discipline.tsx:819`.

### 8.4 `DELETE /attendance/adjustments/{id}` (`:137-153`)

- **Permission:** as §8.3, then the same `guard()` checks on the adjustment's employee and date.
- **`200 { "ok": true }`** (not 204).
- Errors: 403; 404 unknown id **[I — model message]**; 422 `date` from `guard()`.
- Side effects: soft-deletes the adjustment; audit `points-undo`; notification (+ push) to the
  employee. **Web caller:** `discipline.tsx:656`.

## 9. Dashboards and insights

All six routes: bearer auth, 240/min, no extra throttle, read-only (no side effects, no audit).

| Method & path | Purpose | Mobile |
|---|---|---|
| `GET /dashboards/{section}` | KPI dashboard per business area | Later |
| `GET /insights/project/{project}` | project workspace: record detail + costing + timeline | Later |
| `GET /insights/portal/{client}` | one client's projects, contracts, invoices, tickets, acceptance | Later |
| `GET /insights/org` | organisation chart | Later |
| `GET /insights/costing` | project costing table (finance) | No — a wide finance table; unsure, could become Later |
| `GET /insights/capacity` | resource-allocation load per employee | No — unsure, same reasoning |

### 9.1 `GET /dashboards/{section}` (`DashboardController.php:27-63`)

- **Path:** `section` matches `[a-z]+` at the router; a value outside the table below → 404
  (`abort_unless(isset(self::SECTIONS[$section]), 404)`, empty message).
- **Permission** (`:32-36`):
  `$user->isSuper() || ($section === 'ceo' && $user->role === 'ceo') || (every listed module passes Permissions::canModule($user, 'view', $m) && ($section !== 'am' || Permissions::can($user, 'view', 'clients')))`
  — otherwise **403** `{"message":"You do not have access to this dashboard."}`.

| `section` | Modules that must be viewable | KPIs | `extras` charts |
|---|---|---|---|
| `ceo` | `finance` + `projects` + `sales` (or role `ceo`) | 8 | 3 |
| `sales` | `sales` | 8 | 2 |
| `projects` | `projects` | 8 | 0 |
| `pm` | `projects` | 4 — **different response shape**, below | — |
| `finance` | `finance` | 8 | 2 |
| `hr` | `hr` | 7 | 0 |
| `engineering` | `engineering` | 8 | 0 |
| `ai` | `ai` | 7 | 0 |
| `marketing` | `marketing` | 6 | 0 |
| `support` | `support` | 4 | 0 |
| `am` | `am` **and** `can(view, clients)` | 6 | 0 |
| `workspace` | none — every signed-in account | 4 | 0 |

- **Query:** `from` `nullable|date_format:Y-m-d`; `to`
  `nullable|date_format:Y-m-d|after_or_equal:from`; `task_view` `nullable|in:due,overdue,all`
  (validated and used **only** for `pm`, default `due`). Validation runs after the permission
  check, so an unauthorised caller gets 403 even with bad dates.
- **Errors:** 404; 403; 422 (`from`, `to`, `task_view`).
- **Web caller:** `resources/js/features/dashboard/dashboard-page.tsx:51`.

**`200` for every section except `pm`:**

```jsonc
{ "section": string,
  "kpis":   [ { "label": { "ar", "en" }, "value": number /* 2 dp */, "route": "module/page",
                "icon": string, "kind": "n" | "m" | "%" | "x" } ],
  "series": { "title": { "ar", "en" }, "kind": "n" | "m",
              "data": [ { "label": { "ar", "en" }, "value": number } ], "route": string },
  "trend":  { "title": { "ar", "en" }, "kind": "n" | "m", "route": string | null,
              "data": [ { "month": "YYYY-MM", "value": number } ] },          // 6 months
  "extras": [ { "title": { "ar", "en" }, "kind": "n" | "m",
                "data": [ { "label": { "ar", "en" }, "value": number } ], "route": string } ],
  "attention": Brief[],                       // see below; `am` adds "due": date | null to each
  "attention_route": string | null,
  "pending": ApprovalRow[],                   // ≤ 6
  "upcoming": [ Brief + { "time": "HH:MM" | null } ],          // ≤ 5 calendar events from today; [] without calendar view
  "notifications": [ Brief + { "target_type": string | null, "target_id": string | null } ] }   // my latest 5
```

- `kind`: `n` count, `m` money (company currency), `%` percent, `x` ratio
  (`app/Erp/Metrics.php:52-55, 288`). Labels are bilingual objects, **not** localised by
  `X-Locale` — pick the language client-side.
- `route` and `attention_route` are **web SPA paths** (`sales/leads`, `home/tasks`, `am/design`,
  …). A mobile client must map the ones it supports to its own screens and ignore the rest.
- `attention` (`DashboardController.php:65-99`): `workspace` → my 5 tasks by due date, or my
  open design/video requests when I cannot view tasks; `am` → up to 6 open design/video
  requests, soonest due first; every other section → up to 5 projects with status 2 or 3 (At
  risk / Delayed), or `[]` without project view.
- `attention_route`: `workspace` → `home/tasks` | `am/design` | `am/motion` |
  `home/notifications`; `am` → `am/design`; otherwise `null`.
- Figures are **company-wide** SQL aggregates, not scoped to the viewer (`Metrics.php:10-14`),
  except in the `workspace` section. Authorisation is by module only.
- The `workspace` and `am` attention lists still filter on obsolete stage numbers
  (`status != 7`, `status < 6`), so finished work is not excluded (§19).

**`200` for `pm`** (`app/Erp/ProjectManagerDashboard.php:55-92`):

```jsonc
{ "section": "pm", "today": "YYYY-MM-DD",
  "kpis": [ /* 4 × KPI, kind "n", integer value */ ],
  "projects": { "total": int,
                "data": [ Brief + { "end": date | null, "progress": float | null,
                                    "tasks_total": int, "tasks_completed": int } ] },   // ≤ 5
  "tasks": { "view": "due" | "overdue" | "all", "total": int, "overdue": int,
             "data": [ Brief + { "project": id | null, "owner": id | null,
                                 "priority": int | null, "overdue": bool } ] },         // ≤ 5
  "refs": { "projects": { "<id>": Ref }, "employees": { "<id>": Ref } } }
```

No `series`, `trend`, `extras`, `attention`, `attention_route`, `pending`, `upcoming` or
`notifications` keys for `pm` — the parser must branch on `section`.

**[R]** Mobile: `workspace` is the natural "My day" card source (works for every role); the
other sections are management views for a later release. Render `kpis` as tiles, `trend` as a
six-point sparkline.

### 9.2 `GET /insights/project/{project}` (`InsightController.php:128-147`)

- **Permission:** `RecordService::find('projects', $project, $user)` — 403 without `view` on
  projects, 404 "Record not found." when the project is not visible.
- **Parameters:** none besides the path id.
- `200` = the record-detail envelope of §4.2 (`data, refs, related, comments, activity,
  warnings, abilities`) **plus**:

```jsonc
  "costing": Costing | null,       // null unless the finance rule of §9.5 holds for the caller
  "timeline": [ { "id", "action", "module", "actor", "name", "at": ISO8601 | null } ]   // 40 newest audit entries
```
  `timeline` covers the project **and** the related records listed in `related`.
- **Web caller:** `resources/js/features/projects/project-workspace-page.tsx:127`.
- **[R]** One call renders a whole project screen; prefer it to `GET /records/projects/{id}`
  when the project tab is built.

### 9.3 `GET /insights/portal/{client}` (`:69-85`)

- **Permission:** `RecordService::find('clients', $client, $user)` — 403 / 404.
- `200`:

```jsonc
{ "client": Record<clients>,
  "groups": [ { "type": "projects" | "contracts" | "invoices" | "tickets" | "acceptance",
                "items": Brief[] } ] }      // ≤ 20 newest per group; invoices add "total": float, "paid": float
```
  A group is present only for types the caller may view (so `groups` can be `[]`).
- **Web caller:** `resources/js/features/clients/portal-page.tsx:61`.

### 9.4 `GET /insights/org` (`:88-108`)

- **Permission: none beyond sign-in [V].** The method contains no `Permissions` call and no
  `abort`; any active account — including roles with no HR access — receives every non-deleted
  employee whose status is not 3: name, code, job title, department, status and reporting line.
- `200 { "data": Node[], "total": int }` with
  `Node = { id, code, name, job, department, status: int, reports: Node[] }`. Roots are employees
  without a manager, or whose manager is not in the list.
- **Web caller:** `resources/js/features/hr/org-chart-page.tsx:81`.
- **[R]** Usable as a staff directory, but report the missing check to the backend owner before
  building on it — a fix would likely turn this into a 403 for most roles.

### 9.5 `GET /insights/costing` (`:20-34`, `costingFor` `:45-67`)

- **Permission:**
  `abort_unless(Permissions::canModule($user, 'view', 'finance') || Permissions::canModule($user, 'approve', 'projects'), 403, __('You do not have access to these records.'))`.
- **Query:** `project` — optional project id (not validated; an unknown id yields `data: []`).
- `200 { "data": Costing[] }` — ≤ 100, by project name:

```jsonc
Costing = { "project": Brief, "contract_value": float, "approved_changes": float, "budget": float,
            "labor": float, "direct": float, "actual_cost": float, "variance": float,
            "billed": float, "collected": float, "recognized": float, "profit": float,
            "margin": float | null }       // percent; null when nothing is recognised
```
  A caller who passes the finance rule but cannot view projects still gets every project
  (`:26-28`).
- **Web caller:** `resources/js/features/projects/costing-page.tsx:59`.

### 9.6 `GET /insights/capacity` (`:110-126`)

- **Permission:** `abort_unless(Permissions::can($request->user(), 'view', 'allocations'), 403)`
  — empty message.
- `200 { "data": [ { "id": employeeId, "name", "code", "allocation": float /* % */,
  "hours": float, "available": float /* max(0, 40 − hours) */, "assignments": int,
  "overallocated": bool /* allocation > 100 */ } ] }` — active allocations only, highest
  allocation first.
- **Web caller:** `resources/js/features/projects/capacity-panel.tsx:31`.

## 10. Unified inbox (`InboxController.php`)

| Method & path | Limit | Purpose | Mobile |
|---|---|---|---|
| `GET /inbox/threads` | 240/min | conversation list | Later |
| `GET /inbox/threads/{conversation}` | 240/min | one conversation with its messages | Later |
| `POST /inbox/threads/{conversation}/messages` | + `throttle:30,1` | reply or internal note | Later |

**Model [V]** (`resources/erp/catalog.json`, `RecordPresenter.php:201-207`). Conversations and
messages are ordinary catalog entities (`conversations`, `messages`, module `comms`), so the
generic records API of §4 can also list, create and edit them.

- **Conversation** record keys: `id, code, name, status, client, owner, channel, priority,
  notes, last_message_at, lock_version, created_by, created_at, updated_at`.
  `status`: 0 Open · 1 Assigned · 2 In progress · 3 Waiting for client · 4 Resolved · 5 Closed.
  `priority`: 0 Low · 1 Normal · 2 High · 3 Critical.
  `channel` (index, `app/Erp/Messaging/Channels.php:8-16`): 0 Email · 1 WhatsApp · 2 Website ·
  3 Referral · 4 Paid ads · 5 Internal · 6 Facebook (comments) · 7 Instagram · 8 TikTok ·
  9 LinkedIn · 10 Snapchat · 11 Google · 12 Messenger. The provider identifiers
  (`external_ref`, `provider_account_id`) are not returned.
- **Message** record keys: `id, code, name, status, conversation, owner, channel, date, notes,
  internal: bool, direction: "in" | "out", sent_at: ISO8601 | null, delivery_status,
  lock_version, created_by, created_at, updated_at`. **The text is in `notes`.** `name` is the
  sender's name (inbound), "Reply · <thread name>" or "Internal note".
  `delivery_status` ∈ `received` (inbound) | `internal` | `logged` | `sent` | `failed` |
  `delivered` | `read`.
- **Text only.** Incoming media arrives as a placeholder such as `[image]`
  (`MetaWebhookController.php:62,111`); messages carry no attachments.

### 10.1 `GET /inbox/threads` (`:25-43`)

- **Permission:** `abort_unless(Permissions::can($user, 'view', 'conversations'), 403)` — empty
  message. Rows are scoped like any list.
- **Query** (none validated): `section` — `email | whatsapp | facebook | instagram | messenger`
  filters to that channel; any other value (the web sends `inbox`) = all channels; `status` —
  one stage index; `q` — the list search of §4.1.
- `200 { "data": Record<conversations>[], "refs": Refs }` — threads with a `last_message_at`
  first, newest first; **max 200, no pagination, no unread counter, no last-message preview**.
- **Web caller:** `resources/js/features/comms/inbox-page.tsx:118`, refetched every **60 s**
  (`:121`).

### 10.2 `GET /inbox/threads/{conversation}` (`:45-64`)

- **Permission:** `RecordService::find('conversations', $conversation, $user)` — 403 / 404.
- `200`:

```jsonc
{ "thread": Record<conversations>, "refs": Refs,
  "messages": Record<messages>[],          // the latest 300, returned oldest → newest
  "client": { id, code, name, email, phone, status } | null,
  "tickets": Brief[],                      // ≤ 5 newest tickets of that client; [] without ticket view
  "can_reply": bool }                      // Permissions::access($user, 'create', 'messages') === 'all'
```
- There is **no `since` / cursor / `after` parameter**: every call returns the whole window.
  A thread with more than 300 messages cannot be paged back through this endpoint; the generic
  list `GET /records/messages?filter[conversation]=<id>` (§4.1) is the paginated alternative
  **[I — follows from the generic filter rules, not exercised]**.
- Opening a thread does not mark anything as read — there is no read state for conversations.
- **Web caller:** `inbox-page.tsx:347`, refetched every **30 s** (`:348`).

### 10.3 `POST /inbox/threads/{conversation}/messages` (`:66-127`)

- **Permission:**
  `abort_unless(Permissions::access($user, 'create', 'messages') === 'all', 403, __('You do not have permission to reply.'))`,
  then `find` on the conversation (403 / 404).
- **Body:** `text` `required|string|max:<limit>`; `internal` `sometimes|boolean`.
  `limit` = 1000 for a non-internal reply on Messenger (12) or Instagram (7); 4000 for every
  other channel and for all internal notes.
- **Header `Idempotency-Key` — honoured [V]** (optional, ≤ 64 chars; a longer value is ignored).
  The stored key is derived from user + thread + header value, so the same UUID on another
  thread is a different key. A retry returns the **first** response body with 201 and sends
  nothing. Keys live 2 days. Concurrent duplicates wait on a lock for up to 20 s
  (`Cache::lock($key, 45)->block(20, …)`); if the lock cannot be obtained the request fails with
  a 500 **[I]**. The React inbox does not send the header; a mobile client should **[R]**.
- **`201`** — in every case where the message was stored:

```jsonc
{ "data": Record<messages>,
  "delivery": { "status": "internal" | "logged" | "sent" | "failed",
                "provider_id": string | null, "error": string | null } }
```
- **201 does not mean delivered.** Delivery to the provider happens synchronously inside the
  request (`app/Erp/Messaging/Dispatcher.php`, 15 s provider timeout); when the provider refuses
  or times out the message is still saved with `delivery_status: "failed"` and the response is
  still 201. The client **must** read `delivery.status`:

| `delivery.status` | Meaning | UI **[R]** |
|---|---|---|
| `sent` | accepted by the provider (WhatsApp Cloud API text, Messenger / Instagram message, Facebook comment reply, or mail) | normal bubble; WhatsApp may later advance to `delivered` / `read` via webhook |
| `logged` | no provider is configured for that channel — the reply is only recorded. This is the default for email and WhatsApp (`config/erp.php:9-12`) | bubble with a "recorded, not sent" hint |
| `internal` | internal note, never sent to the customer | note style |
| `failed` | provider error; `delivery.error` has the text | error bubble; a "retry" must use a **new** `Idempotency-Key` and will create a second message row |

- **Errors:** 403; 404; 422 `text` (missing / over the channel limit); 429 (30/min, shared
  counter §1.3).
- **Side effects:** a `messages` row; a non-internal reply bumps the thread's
  `last_message_at`; audit `reply` or `note` on `conversations`. The thread's `status` and
  `owner` are **not** changed — use `PATCH /records/conversations/{id}` for that.
- **Web caller:** `inbox-page.tsx:581`.

### 10.4 Freshness: polling only

- **No realtime channel exists [V].** There is no `config/broadcasting.php`, no
  `routes/channels.php`, no `ShouldBroadcast` event, and no WebSocket / SSE / Echo / Pusher /
  Reverb dependency in `app/`, `config/`, `routes/`, `resources/js`, `composer.json` or
  `package.json` (only `BROADCAST_CONNECTION=log` in `.env.example:44`).
- Web polling intervals: `/counts` 60 s, inbox list 60 s, open thread 30 s, attendance board
  60 s.
- **Inbound messages create neither an in-app notification nor a push**
  (`app/Erp/Messaging/InboundMessages.php` never calls `Notifier`). A mobile inbox therefore
  learns about new customer messages only by polling.
- **[R]** Poll the open thread every 15–30 s and the list every 60 s **only while the screen is
  visible**; stop in the background. Diff by message `id` client-side, since the server returns
  the full window each time.
- Inbound traffic enters through the provider webhooks of §15.

## 11. AI workflows (`WorkflowController.php`, `app/Erp/Ai/WorkflowRunner.php`)

| Method & path | Limit | Purpose | Mobile |
|---|---|---|---|
| `PUT /workflows/{workflow}/graph` | 240/min | save the node graph of a flow | No (canvas editor) |
| `POST /workflows/{workflow}/runs` | + `throttle:20,1` | start a run | No — unsure: the call itself is simple, so "Later" if run-from-phone is wanted |

Entities: `flows` (table `workflows`; record keys `owner, agent, notes` + extra `graph`) and
`runs` (table `workflow_runs`; `agent, flow, date, seconds, amount, notes` + extras `steps[]`,
`started_at`, `finished_at`). Both are catalog entities, readable through §4.

**Run `status`:** `0` awaiting human approval · `1` running · `2` succeeded · `3` failed
(`WorkflowRunner.php:22-23`; the catalog labels are Scheduled / Running / Succeeded / Failed).

### 11.1 `PUT /workflows/{workflow}/graph` (`:18-41`)

- **Body:** `graph` `required|array`; `graph.nodes` `present|array|max:60`; `graph.edges`
  `present|array|max:200`; `lock_version` `required|integer`. Validation runs **before** the
  permission check.
- **Permission:** `abort_unless(Permissions::access($user, 'edit', 'flows') === 'all', 403)`
  (empty message), then `find('flows', …)` → 403 / 404.
- **Normalisation** (`WorkflowRunner::normalise`, `:221-255`): node =
  `{ id (≤ 64), kind ∈ trigger|agent|action|condition|approval, x, y, label (≤ 120), config }`
  with `config` keys limited to `instructions, task, action, message, field, op, value`; edge =
  `{ from, to, branch: "true" | "false" | null }`. Invalid nodes and edges are **silently
  dropped**, so the saved graph may differ from the submitted one.
- **`200 { "data": Record<flows> }`** including `graph` and the incremented `lock_version`.
- **Errors:** 422 (shape; `graph` "A workflow can only have one trigger."); 403; 404; **409**
  "Someone else changed this record. Reload it and try again." when `lock_version` is stale.
- Side effects: audit `graph` on `flows`.
- **Web caller:** `resources/js/features/ai/flow-editor-page.tsx:669`.

### 11.2 `POST /workflows/{workflow}/runs` (`:43-52`)

- **Body:** `input` `sometimes|array` — a free-form object handed to the run.
- **Permission:**
  `abort_unless(Permissions::access($user, 'create', 'runs') === 'all' || Permissions::access($user, 'edit', 'flows') === 'all', 403)`
  (empty message), then `find('flows', …)`.
- **`202 { "data": Record<runs> }`** with `status: 1`, `steps: []` and `started_at` set. The run
  has **not** executed yet.
- **Asynchronous:** `RunWorkflow::dispatch($run->id)` (`app/Jobs/RunWorkflow.php`; one attempt,
  600 s timeout, no overlap per run). The queue connection defaults to `database`
  (`config/queue.php:16`), so nothing happens unless a queue worker is running on the server.
- **Learning the result: poll `GET /records/runs/{id}`** until `status` is `0`, `2` or `3`.
  There is no callback, push or event on completion (a push is sent only when the run pauses for
  approval). `steps[]` entries:
  `{ node, kind, status: "ok" | "failed" | "waiting" | "rejected", output (≤ 4000 chars), at: ISO8601, model?, input_tokens?, output_tokens?, action? }`.
  On completion `amount` = estimated cost in the company currency, `seconds` = execution time,
  `notes` = an outcome sentence, `finished_at` is set.
- **Status 0** = paused at an `approval` node: approvers are notified (in-app + push + optional
  email) and decide with `POST /records/runs/{id}/decision` (§4.7; approval stages: pending 0,
  approve 2, reject 3). Approving resumes the run (`app/Erp/Hooks/RunHooks.php`). Since `runs`
  has an approval block, such a run also shows up in `GET /approvals` for its approvers **[I]**.
- A worker crash marks a still-running run as failed (`RunWorkflow.php:35-43`). Agent nodes are
  simulated unless the server is configured with a real AI driver and key
  (`app/Erp/Ai/AiClient.php:26-31`).
- **Errors:** 422 `graph` "Add a trigger and connect it to another node."
  (`WorkflowRunner.php:35-37`); 403; 404; 429.
- Side effects: a `runs` record; audit `run` on `flows`.
- **Web caller:** `flow-editor-page.tsx:705` — shows a toast with "Open run"; it does not poll.
- **[R]** If the mobile app ever starts runs: poll every 3–5 s with a cap (the job may take up
  to 10 minutes), and show "queued" while `status` stays 1 with an empty `steps`.

## 12. Ad campaigns (`AdsController.php`) and ad-platform OAuth

All 15 API routes: bearer auth, 240/min plus the limit shown. **Mobile: No** for the whole
section (campaign building and management are desktop work). The two read-only views
(`GET /ads/{platform}`, `GET /ads/campaigns/{id}/crm`) are the only candidates for a later
"marketing glance" screen — unsure, so they are marked No/Later.

- `{platform}` is constrained at the router to `meta|tiktok|google|snap|linkedin`
  (`AdSync::PLATFORMS`, `app/Erp/Ads/AdSync.php:18`, `routes/api.php:84`); anything else is a
  route 404.
- **Permission helper** (`:694-700`):
  `abort_unless(Permissions::access($user, $action, 'campaigns') === 'all', 403, 'You do not have access to the campaigns.')`
  — the "Action" column below is the `$action` each endpoint passes. `campaigns` belongs to
  module `marketing`; default grants: CEO and account manager every action; media buyer
  view/create/edit/export; sales manager view (`app/Erp/Permissions.php:36-70`).
- **"Connected" guard** (`:689-692`):
  `abort_unless(Platforms::for($platform)?->ready(), 422, 'This platform is not connected yet.')`
  — a 422 **without `errors`**. It always fails for `google` and `snap` (no integration exists).
- A refusal from the ad platform (`AdsException`) is converted to a 422 validation error under
  the named field (`:720-727`).

| # | Method & path | Action | Extra limit | Purpose | Mobile |
|---|---|---|---|---|---|
| 1 | `GET /ads/{platform}` | `view` | — | dashboard: accounts, KPIs, funnel, daily series, campaigns | No / Later |
| 2 | `GET /ads/campaigns/{id}/crm` | `view` | — | CRM outcome of one campaign's leads | No / Later |
| 3 | `POST /ads/{platform}/sync` | `view` | `6,1` | pull fresh figures from the platform | No |
| 4 | `PATCH /ads/campaigns/{id}` | `edit` | `30,1` | change daily budget / pause / resume | No |
| 5 | `DELETE /ads/campaigns/{id}` | `delete` | `20,1` | remove a campaign on the platform and locally | No |
| 6 | `DELETE /ads/{platform}/connection` | `delete` | — | drop the stored OAuth connection (TikTok / LinkedIn) | No |
| 7 | `PATCH /ads/accounts/{id}` | — | — | **broken: no controller method** (§12.5) | No |
| 8 | `POST /ads/{platform}/campaigns` | `create` | `20,1` | create a campaign (+ ad set + ad) | No |
| 9 | `GET /ads/{platform}/assets` | `create` | — | builder lookups: pages, pixels, audiences, objectives… | No |
| 10 | `GET /ads/{platform}/locations` | `create` | `60,1` | location typeahead | No |
| 11 | `GET /ads/{platform}/targeting` | `create` | `60,1` | interest / facet typeahead | No |
| 12 | `GET /ads/{platform}/languages` | `create` | `60,1` | language typeahead (Meta) | No |
| 13 | `GET /ads/{platform}/pages/{page}/posts` | `create` | — | a Facebook page's posts (`page` = digits) | No |
| 14 | `GET /ads/{platform}/pages/{page}/forms` | `create` | — | a page's lead forms (`page` = digits) | No |
| 15 | `GET /ads/geocode` | `create` | `60,1` | place ↔ coordinates lookup for the audience map | No |

### 12.1 `GET /ads/{platform}` (`:40-74`; report in `app/Erp/Ads/AdsReport.php:26-119, 200-219`)

- **Query:** `from`, `to` (`nullable|date_format:Y-m-d`, `to` `after_or_equal:from`); `account`
  (ad-account id).
- `200`:

```jsonc
{ "platform": string, "supported": bool, "connected": bool,
  "connection": null | { configured, connected, name, connected_at, expires_at, expired,
                         connect_url, callback_url },                  // tiktok / linkedin only
  "objectives": string[], "min_daily": number /* meta 1, tiktok 50, linkedin 10 */,
  "budget_limit": float /* % rise that needs approval, default 20 */,
  "abilities": { "edit": bool, "create": bool, "delete": bool }, "builder": string[],
  "accounts": [ { id, external_id, name, currency, enabled, client_id, client, synced_at,
                  sync_error, leads_synced_at, leads_error } ],
  "currency": string,
  "kpis": { spend, impressions, clicks, ctr, leads, results, cpl, qualified, qualified_rate,
            deals, revenue, roas },
  "funnel": [ { "key": "impressions" | "clicks" | "leads" | "qualified" | "deals",
                "value": int, "rate": float | null } ],
  "daily": [ { "date", "spend": float, "results": int, "leads": int } ],
  "campaigns": [ { id, code, name, external, status: int, external_status, objective,
                   daily: float | null, campaign_budget: bool, client: string | null, spend,
                   impressions, clicks, ctr, reach, cpc, cpm, frequency, buying_type,
                   amount: float | null, date, end, results, leads, qualified, cpl, deals,
                   revenue, roas } ] }
```
  Rates are percentages or `null`. Campaign `status`: 0 Active · 1 Paused · 2 Completed ·
  3 Archived.
- Errors: 403; 422 (dates). **Web caller:** `resources/js/features/marketing/ads-page.tsx:63`.

### 12.2 `GET /ads/campaigns/{id}/crm` (`:76-82`; `AdsReport.php:122-168`)

- **Query:** `from`, `to` as above. 404 when the campaign is not visible to the caller.
- `200 { campaign: { id, name, code }, total, hot, warm, cold, fit, not_fit,
  quality: float | null, pipeline: { lead, prospect, opportunity, won, lost },
  score: float | null, spend, cost_per_hot: float | null, deals, revenue, roas: float | null,
  leads: [ { id, code, name, status, temperature: int | null, fit: int | null,
  score: float | null, owner: string | null, created_at } ] }` — `leads` ≤ 50.
- **Web caller:** `ads-page.tsx:756`.

### 12.3 Management calls

**`POST /ads/{platform}/sync`** (`:85-97`, `throttle:6,1`)
- Permission: action **`view`** — although the call writes data (§19). 422 when not connected.
- Synchronous round-trip to the platform. `200 { "data": [ { account, campaigns: int, rows: int } ] }`;
  for `meta` also `"leads": [ { account, created: int, linked: int, error?: string } ]`.
- Side effects: campaign and insight rows refreshed; new `leads` records for Meta lead forms.
- **Web caller:** `ads-page.tsx:66`.

**`PATCH /ads/campaigns/{id}`** (`:100-124`, `throttle:30,1`) — action `edit`
- Body: `daily` `sometimes|numeric|min:1|max:100000000`; `active` `sometimes|boolean`; `reason`
  `nullable|string|max:500`.
- `200 { "applied": true, "campaign": { id, daily, status: int } }`.
- **`202 { "applied": false, "message": string, "request": { id, code } }`** when the daily
  budget rises by more than `budget_limit` %: a `budgetChanges` record is created at "Pending
  approval", approvers are notified, and approving it (§4.7) applies the change
  (`app/Erp/Ads/CampaignControl.php:66-86, 595-608`).
- 422 fields: `campaign` (not linked to a connected platform), `status` (completed / archived),
  `daily` (ad-set budgets, lifetime budget, platform refusal), `active` (platform refusal).
- Side effects: the change is applied on the platform first, then audit `budget` / `activate` /
  `pause`; the campaign's `lock_version` is incremented.
- **Web caller:** `ads-page.tsx:461` (toggle), `:653` (budget).

**`DELETE /ads/campaigns/{id}`** (`:296-303`, `throttle:20,1`) — action `delete`
- `204`, empty body. Removes the campaign on the platform, archives and soft-deletes it locally;
  audit `delete`. 422 `campaign` on a platform refusal; 404 when not visible.
- **Web caller:** `ads-page.tsx:481`.

**`DELETE /ads/{platform}/connection`** (`:599-609`) — action `delete`
- 404 unless the platform is `tiktok` or `linkedin`. `204`. Deletes the stored OAuth connection;
  audit `disconnect`. **Web caller:** `ads-page.tsx:859`.

### 12.4 Campaign builder

**Lookups** — all action `create`, all read-only:

| Endpoint | Source | Contract |
|---|---|---|
| `GET /ads/{platform}/assets?account=` | `:306-368` | 422 when not connected. **meta:** `{ pages: [{id, name, picture, instagram, instagram_username}], instagram: [{id, username, page?}], audiences: [{id, name, subtype, size}], pixels: [{id, name}], apps: [{id, name, stores[]}], objectives[], destinations: {objective: {location: [goals]}}, calls_to_action[] }`. **tiktok** (422 "Choose the ad account first." without a valid `account`): `{ identities: [{id, type, name}], objectives[], age_groups[], calls_to_action[] }`. **linkedin:** `{ objectives[], bidding: {objective: [strategy]}, facets: {facet: "search"\|"list"\|"fixed"}, include_only[], clashes: [[a, b]], lists: {facet: [{urn, name}]}, forms: [{id, name}], calls_to_action[], min_lifetime }`. Web: `campaign-builder.tsx:279`, `linkedin-builder.tsx:106` |
| `GET /ads/{platform}/locations?q=&account=` | `:370-388` | `q` shorter than 2 chars → `{ data: [] }`; TikTok needs `account`. `{ data: [ { key, type, name, label, country? } ] }` (≤ 15). Web: `campaign-builder.tsx:826` |
| `GET /ads/{platform}/targeting?q=&account=&facet=` | `:257-279` | `meta` and `linkedin` only (others 404). meta: `{ data: [ { id, name, type, path[], size: int \| null } ] }`; linkedin (needs `facet`): `{ data: [ { urn, name } ] }`. 422 "Choose what to search." Web: `campaign-builder-parts.tsx:138`, `linkedin-builder.tsx:518` |
| `GET /ads/{platform}/languages?q=` | `:282-293` | `meta` only. `{ data: [ { key: int, name } ] }`. Web: `campaign-builder-parts.tsx:240` |
| `GET /ads/{platform}/pages/{page}/posts` | `:390-396` | `meta` only. `{ data: [ { id, message (≤ 280), created_at, picture, url } ] }`. Web: `campaign-builder.tsx:1040` |
| `GET /ads/{platform}/pages/{page}/forms` | `:398-404` | `meta` only. `{ data: [ { id, name, active: bool, leads: int } ] }`. Web: `campaign-builder.tsx:1046` |
| `GET /ads/geocode?q=` or `?lat=&lng=` | `:410-438` | `q` `nullable\|string\|max:160`; `lat` `nullable\|required_without:q\|numeric\|between:-90,90`; `lng` `nullable\|required_without:q\|numeric\|between:-180,180`. `{ data: { lat, lng, bbox: [4 floats] \| null, name } \| null }`. Server-side OpenStreetMap Nominatim lookup, cached 30 days. Web: `audience-map.tsx:46,63` |

**`POST /ads/{platform}/campaigns`** (`:131-176`, `:612-667`, `throttle:20,1`) — action `create`

- 422 "This platform is not connected yet." first.
- **`201 { "data": { id, code, external, status?: int } }`** (`status` is absent for a Meta
  campaign created without `ad`).
- Side effects: campaign (+ ad set + ad, with media upload) created **on the platform**;
  half-built campaigns are removed on a refusal; a local `campaigns` record; audit `create`.
  The request can take minutes for video — the server waits for Meta to process it
  (`CampaignControl.php:544-560`).
- Media ids (`ad.image`, `ad.video`, `ad.cards.*.image`, `ad.media`) must be **attachment ids
  the same user uploaded (§7.1) and has not yet linked to a record** (`adFile()`, `:241-251`),
  else 422.
- **Web callers:** `campaign-builder.tsx:362`, `platform-builder.tsx:117`,
  `linkedin-builder.tsx:128`.

*Meta — base rules* (`:138-148`): `account` `required|string|exists:ad_accounts,id` (platform
meta, enabled); `name` `required|string|max:160`; `objective`
`required|in:OUTCOME_LEADS,OUTCOME_SALES,OUTCOME_TRAFFIC,OUTCOME_ENGAGEMENT,OUTCOME_AWARENESS,OUTCOME_APP_PROMOTION`;
`daily` `required|numeric|min:1|max:100000000`; `active` `sometimes|boolean`; `client`
`nullable|string|exists:clients,id` (not deleted); `start` `nullable|date|after_or_equal:today`;
`end` `nullable|date|after:today` (+ `after:start` when `start` is filled); `ad`
`sometimes|array`. Without `ad` only the campaign shell is created.

*Meta — builder rules when `ad` is present* (`validateBuilder`, `:441-596`):

- `destination` `nullable|in:<locations of the objective>`; `goal`
  `nullable|in:<goals of objective + location>` (map in `app/Erp/Ads/MetaDestinations.php:23-52`).
- `audience` `required|array`; `audience.locations` `nullable|array|max:50` with `.*.key`
  `required|string|max:64`, `.*.type` `required|in:country,region,city,geo_market`, `.*.name`
  `required|string|max:160`, `.*.country` `nullable|string|size:2`.
- `audience.interests`, `audience.exclusions` `nullable|array|max:100` with `.*.id`
  `required|string|max:40`, `.*.name` `required|string|max:200`, `.*.type`
  `required|in:interests,behaviors,life_events,industries,income,family_statuses,work_employers,work_positions,education_schools,education_majors,education_statuses,relationship_statuses`.
- `audience.languages` `nullable|array|max:50` (`.*.key` `required|integer|min:1`, `.*.name`
  `required|string|max:80`); `audience.custom`, `audience.excluded` `nullable|array|max:100`
  (`.*` `string|max:40`); `audience.advantage` `sometimes|boolean`.
- `audience.positions` `nullable|array|max:40`, each a `platform:position` key of
  `CampaignControl::POSITIONS` (`app/Erp/Ads/CampaignControl.php:27-32`).
- `audience.pins` `nullable|array|max:50` (`.*.lat` `required|numeric|between:-90,90`, `.*.lng`
  `required|numeric|between:-180,180`, `.*.radius` `required|integer|between:1,80`, `.*.label`
  `nullable|string|max:160`).
- `audience.age_min` `required|integer|min:18|max:65`; `audience.age_max`
  `required|integer|min:18|max:65|gte:audience.age_min`; `audience.genders` `nullable|array`
  (`.*` `integer|in:1,2`); `audience.platforms` `required|array|min:1`
  (`.*` `in:facebook,instagram,threads,messenger,audience_network`); `audience.instagram`
  required when `platforms` contains `threads`, else `nullable|string|max:40`.
- `buying_type` `nullable|in:AUCTION,RESERVED`; `budget_strategy` `nullable|in:campaign,adset`;
  `frequency_cap` required when `buying_type=RESERVED`, `nullable|integer|min:1|max:90`;
  `budget_type` `nullable|in:daily,lifetime`; `bid_strategy`
  `nullable|in:LOWEST_COST_WITHOUT_CAP,COST_CAP,LOWEST_COST_WITH_BID_CAP`; `bid_amount` required
  for `COST_CAP` / `LOWEST_COST_WITH_BID_CAP`, `nullable|numeric|min:0.01|max:1000000`;
  `spend_cap` `nullable|numeric|min:1|max:100000000`; `special`
  `nullable|in:HOUSING,EMPLOYMENT,FINANCIAL_PRODUCTS_SERVICES,ISSUES_ELECTIONS_POLITICS`.
- `pixel` required for goals `OFFSITE_CONVERSIONS` / `VALUE`, `nullable|string|max:40`; `event`
  same condition, `in:<MetaAds::PIXEL_EVENTS>` (only `PURCHASE` for goal `VALUE`); `attribution`
  `nullable|in:7d_click_1d_view,7d_click,1d_click_1d_view,1d_click`.
- `app` required when the location is `app`, `nullable|array`; `app.id` `string|max:40`;
  `app.store` `url:https|max:500`.
- `ad` `required|array`; `ad.type` `required|in:post,new` (only `new` unless the location is
  `website` or `on_ad`); `ad.page` `required|string|max:40`; `ad.post` required when
  `type=post`, `nullable|string|max:80`; `ad.link` required for `new` with location `website` /
  `on_ad`, `nullable|url:https,http|max:1000`; `ad.format` `nullable|in:image,video,carousel`;
  `ad.video` required when `format=video`, `nullable|string|size:26`; `ad.cards` required when
  `format=carousel`, `nullable|array|min:2|max:10` (`.*.image` `required|string|size:26`,
  `.*.headline`, `.*.description` `nullable|string|max:255`, `.*.link`
  `nullable|url:https,http|max:1000`); `ad.description` `nullable|string|max:255`; `ad.caption`
  `nullable|string|max:100`; `ad.url_tags` `nullable|string|max:500` +
  `regex:/^\??[^\s?#]+=[^\s#]*$/`; `ad.messages` `nullable|array|max:4`
  (`.*` `nullable|string|max:2000`); `ad.headlines` `nullable|array|max:4`
  (`.*` `nullable|string|max:255`); `ad.message` required for `new`,
  `nullable|string|max:2000`; `ad.headline` `nullable|string|max:255`; `ad.cta`
  `nullable|in:<CampaignControl::CALLS_TO_ACTION>`; `ad.image` `nullable|string|size:26`;
  `ad.form` required when the location is `instant_form`, `nullable|string|max:40`; `ad.apps`
  required when the location is `messaging`, `nullable|array|min:1`
  (`.*` `in:messenger,instagram,whatsapp`); `ad.phone` required when the location is `calls`,
  `nullable|string` + `regex:/^\+[1-9][0-9]{7,14}$/`.
- Cross-field 422s (`:547-593`): Advantage+ with `age_min` above 25; a special category without
  a country or with a narrowed audience; lifetime budget without `end`; extra texts with a
  carousel / non-link locations / no image; neither a location nor a pin; reservation rules
  (objective, dates, destination, goal).
- An objective outside the builder map → 422 `{message}` "Build this objective in Ads Manager…"
  (no `errors`).

*TikTok and LinkedIn — base rules* (`createOn`, `:616-645`): `account`
`required|string|exists:ad_accounts,id` (that platform, enabled); `name`
`required|string|max:100`; `objective` `required|in:` TikTok `TRAFFIC,REACH,VIDEO_VIEWS` /
LinkedIn `WEBSITE_VISIT,BRAND_AWARENESS,ENGAGEMENT,VIDEO_VIEW,LEAD_GENERATION`; `daily`
`required|numeric|min:<50 TikTok | 10 LinkedIn>|max:100000000`; `active`, `client`, `start`,
`end` as for Meta; `audience` `required|array`; `audience.locations`
`required|array|min:1|max:50` (`.*.key` `required|string|max:120`, `.*.name`
`required|string|max:160`).

*TikTok extras* (`:630-641`): `audience.age_groups` `nullable|array`
(`.*` `in:AGE_18_24,AGE_25_34,AGE_35_44,AGE_45_54,AGE_55_100`); `audience.gender`
`nullable|in:GENDER_UNLIMITED,GENDER_MALE,GENDER_FEMALE`; `ad` `required|array`; `ad.identity`
`required|string|max:64`; `ad.identity_type` `nullable|string|max:40`; `ad.video`
`required|string|size:26`; `ad.text` `required|string|max:100`; `ad.link`
`required|url:https,http|max:1000`; `ad.cta`
`nullable|in:LEARN_MORE,SHOP_NOW,SIGN_UP,CONTACT_US,APPLY_NOW,DOWNLOAD,BOOK_NOW,ORDER_NOW,GET_QUOTE`.

*LinkedIn extras* (`linkedInRules`, `:179-209`): `bid` `nullable|in:<strategies of the
objective>` (max, cap, manual); `bid_amount` required unless `bid=max`,
`nullable|numeric|min:0.01|max:100000`; `budget_type` `nullable|in:daily,lifetime`; `language`
`nullable|in:en,ar`; `expansion`, `network` `sometimes|boolean`; `audience.facets`,
`audience.exclude` `nullable|array` (`.*` `array|max:100`, `.*.*.urn` `required|string|max:200`,
`.*.*.name` `required|string|max:200`); `ad` `nullable|array`; `ad.format`
`nullable|in:image,video`; `ad.media` (attachment id, `size:26`; required when `ad.text` is
filled and the objective is not `WEBSITE_VISIT` / `ENGAGEMENT`); `ad.text`
`nullable|string|max:600`; `ad.headline` `nullable|string|max:200`; `ad.link` (required with
`ad.text` unless `LEAD_GENERATION`; `url:https,http|max:1000`); `ad.cta`
`nullable|in:LEARN_MORE,SIGN_UP,APPLY,DOWNLOAD,VIEW_QUOTE,REGISTER,REQUEST_DEMO,SUBSCRIBE,JOIN,ATTEND,SEE_MORE`;
`ad.form` (required with `ad.text` for `LEAD_GENERATION`; `string|max:120`). Cross-field 422s in
`checkLinkedIn` (`:212-238`): unknown facet, clashing facets, an include-only facet excluded,
lifetime budget without `end` or below 100.

### 12.5 `PATCH /ads/accounts/{id}` — routed to a method that does not exist **[V]**

`routes/api.php:99` reads
`Route::patch('ads/accounts/{id}', [AdsController::class, 'account']);`. Verified for this
document with a grep of the clone: `AdsController.php` declares these public methods only —
`overview, crm, sync, update, create, targeting, languages, destroy, assets, locations,
pagePosts, leadForms, geocode, disconnect` — and `function account` occurs nowhere under
`app/Http/`. The only other hits for the name are unrelated service methods
(`AdSync::account`, `LeadSync::account`, `MetaAds::account`, …) and a test helper.

- The web app does call it: `resources/js/features/marketing/ads-page.tsx:179`,
  `http.patch('/ads/accounts/<id>', { client: <clientId> | null })` — linking an ad account to a
  client.
- At runtime the call fails with a 500 (`BadMethodCallException`) **[I — not executed]**. No
  test covers the route.
- Intended contract (body, response, permission): **not determined** — there is no
  implementation to read. Do not build on it.

### 12.6 Ad-platform OAuth — web routes (`app/Http/Controllers/AdConnectController.php`)

| Method & path | Middleware | Mobile |
|---|---|---|
| `GET /ads/connect/{platform}` (`tiktok|linkedin`) | `web` group + `throttle:10,1`; **no auth middleware** | No |
| `GET /ads/callback/{platform}` (`tiktok|linkedin`) | same | No |

- Paths are at the site root (no `/api/v1`). Authorisation happens inside the controller
  (`guard()`, `:75-88`): no signed-in user → redirect to `/login`;
  `abort_unless(Permissions::access($user, 'edit', 'campaigns') === 'all', 403, __('You do not have access to the campaigns.'))`;
  platform app keys missing → redirect to `/marketing/{platform}?connect_error=<message>`.
- `connect` (`:24-34`) stores a random `state` in the **session** and redirects the browser to
  the platform's consent screen.
- `callback` (`:36-73`) validates the state, exchanges the code, stores the encrypted token
  (`ad_connections`), syncs the last 30 days, writes audit `connect`, then redirects to
  `/marketing/{platform}?connected=1` (or `?connect_error=…`).
- **Browser + session cookie only [I]:** the user is resolved through the default `web` guard
  (`config/auth.php:19`), so a Bearer token does not authenticate these routes. Their URLs are
  surfaced to clients as `connection.connect_url` in `GET /ads/{platform}`. Web: `ads-page.tsx:935`
  (plain link), `:856-869` (reads `connect_error`).
- Background: `docs/tiktok-linkedin-ads.md`, `docs/meta-ads.md`.

## 13. Google Drive storage (`app/Http/Controllers/GoogleDriveController.php`)

All four routes are **Super Admin only** — `abort_unless($request->user()?->isSuper(), 403)`
(`:16-19`, empty message). **Mobile: No.** What matters to a mobile client is only the effect:
when Drive uploads are enabled, attachment uploads and downloads can answer 503 (§7).

| Method & path | Middleware | Purpose |
|---|---|---|
| `GET /api/v1/admin/google-drive` | bearer, 240/min | connection status |
| `PUT /api/v1/admin/google-drive` | bearer, 240/min + `throttle:10,1` | switch Drive uploads on / off |
| `GET /integrations/google-drive/connect` (web) | `auth:sanctum` + `active` + `throttle:10,1` | start the Google consent flow |
| `GET /integrations/google-drive/callback` (web) | same | finish it |

- **`GET /admin/google-drive`** (`:21-35`) → `200 { "data": { configured: bool, connected: bool,
  account_email: string | null, uploads_enabled: bool, folder_url: string | null,
  drive_files: int, error: string | null, local_files: int } }`.
  Web: `resources/js/features/admin/google-drive-settings.tsx:25`.
- **`PUT /admin/google-drive`** (`:99-111`) — body `uploads_enabled` `required|boolean`.
  `200` = the same payload as the GET. Errors: 403; 422 `uploads_enabled`; 422
  `{"message":"Connect the company account first."}` (no `errors`) when not connected; 503 on a
  Drive error (enabling runs the folder set-up against Google). Side effect: every later upload
  goes to Drive. Web: `google-drive-settings.tsx:27`.
- **`GET /integrations/google-drive/connect`** (`:37-50`) — 422
  "Configure Google Drive credentials on the server first." when the server has no Google
  credentials; otherwise stores a state in the **session** (10-minute expiry, bound to the user
  id) and redirects to Google.
- **`GET /integrations/google-drive/callback`** (`:52-97`) — **419** "The connection request
  expired. Start again from ERP settings." on a bad or expired state; otherwise redirects to
  `/admin/settings?drive=connected|cancelled` or flashes `drive_error`. Reconnecting always
  resets `uploads_enabled` to false.
- Although the two web routes sit behind `auth:sanctum`, the flow keeps its state in the session
  and ends in browser redirects, so it needs a browser session **[I]**.
  Web: `google-drive-settings.tsx:52`. Background: `docs/google-drive.md`.

## 14. Administration (`SystemController.php`)

All 14 routes: bearer auth, 240/min (one has an extra throttle). **Mobile: No** for all of them.
"Admin helper" below is `requireAdmin()` (`:353-356`):
`abort_unless($user->isSuper() || Permissions::canModule($user, $action, 'admin'), 403)` — empty
message.

| Method & path | Who may call it (rule in code) |
|---|---|
| `GET /admin/permissions` | admin helper with `view` |
| `PUT /admin/permissions` | **Super Admin only** |
| `GET /admin/settings` | **anyone signed in — no check** |
| `PUT /admin/settings` | admin helper with `edit` |
| `GET /admin/export` | `isSuper()` or `canModule(export, admin)` |
| `POST /admin/import/{type}` | `access(create, <type>) === 'all'` |
| `POST /admin/import-jira` | `access(create, tasks) === 'all'` |
| `GET /admin/invitations` | `access(edit, users) === 'all'` |
| `POST /admin/users/{id}/invite` (+ `throttle:30,1`) | `access(edit, users) === 'all'`; a Super Admin account only by a Super Admin |
| `GET /admin/employees/{id}/account` | `access(view, users) === 'all'` |
| `PUT /admin/employees/{id}/account` | `access(edit|create, users) === 'all'` |
| `GET /admin/backups` | **Super Admin only** |
| `POST /admin/backups` | **Super Admin only** |
| `GET /admin/backups/{name}` | **Super Admin only** |

**Endpoints with no permission check beyond sign-in [V — confirmed in the source for this
document].** Of all the `admin/*` and `insights/*` GET routes, exactly two contain no
`Permissions` call, no `isSuper()` test and no `abort`:

1. **`GET /admin/settings`** — the whole method is
   `return ['data' => Setting::values(), 'editable' => Permissions::canModule($request->user(), 'edit', 'admin')];`
   (`SystemController.php:60-63`). Every active account, whatever its role, receives every
   system setting, including the office IP ranges (`attendance_networks`), the office
   coordinates (`office_location`), the penalty and reward amounts and `ads_lead_owner`. Only
   the `editable` flag depends on permissions.
2. **`GET /insights/org`** — `InsightController.php:88-108` (§9.4).

Every other admin GET is guarded (`permissions` `:32`, `export` `:176`, `invitations` `:292`,
`employeeAccount` `:247`, `backups` `:329`, `downloadBackup` `:347`, Drive status
`GoogleDriveController.php:18`), and the remaining insight GETs are guarded as described in §9.
`GET /dashboards/workspace` is open to everyone by design.

### 14.1 Permission matrix

**`GET /admin/permissions`** (`:30-42`)
- Query: `role` (default `developer`); a value that is not a role key → 404 (empty message).
  Roles: `super, ceo, pm, developer, qa, sales_manager, sales, account, designer, motion,
  media_buyer`.
- `200 { "role": string, "matrix": { "<module>": { "view": bool, "create": bool, "edit": bool,
  "delete": bool, "approve": bool, "export": bool } },
  "actions": ["view","create","edit","delete","approve","export"], "editable": bool }`.
  Modules: `home, sales, clients, projects, engineering, support, am, marketing, finance, hr,
  comms, ai, admin`. `editable` = the viewer is Super Admin and `role !== 'super'`.
- Web: `resources/js/features/admin/permissions-page.tsx:51`.

**`PUT /admin/permissions`** (`:44-58`)
- Permission:
  `abort_unless($user->isSuper(), 403, __('Only a Super Admin can change permissions.'))`.
- Body: `role` `required|in:<roles except super>`; `module` `required|in:<modules>`; `action`
  `required|in:<actions>`; `allowed` `required|boolean`.
- `200 { "matrix": {…} }` for that role. Side effects: the grant changes immediately for every
  user of the role (cache flushed) — their next `GET /me` / `GET /catalog` differs; audit
  `permission` in `admin`. Web: `permissions-page.tsx:55`.

### 14.2 System settings

**`GET /admin/settings`** (`:60-63`) — no permission check (above).
`200 { "data": Settings, "editable": bool }`. Web:
`resources/js/features/admin/settings-page.tsx:99`.

**`PUT /admin/settings`** (`:65-148`) — admin helper with `edit`. Every key is optional
(`sometimes`); only the keys sent are changed. `200 { "data": Settings }`. Errors: 403; 422 per
key. Side effects: audit `settings` with a before/after diff; the new values apply to the next
request of every client (`/app/config`, `/attendance/today`, `GET /me → settings`). Web:
`settings-page.tsx:180`.

All 27 keys of `Setting::DEFAULTS` (`app/Models/Setting.php:11-43`) with the validation applied
by the PUT:

| Key | Default | Validation on `PUT` |
|---|---|---|
| `company_name` | `"FindoGroup"` | `string\|max:120` |
| `currency` | `"EGP"` | **not editable** — the PUT has no rule for it, so it is ignored |
| `timezone` | `"Africa/Cairo"` | `timezone:all` |
| `shift_start` | `"09:00"` | `date_format:H:i` |
| `late_grace_minutes` | `15` | `integer\|min:0\|max:120` |
| `attendance_networks` | `""` | `nullable\|string\|max:500`; every comma/space-separated entry must be an IP address or CIDR range; stored normalised as `"a, b, c"` |
| `checkin_cutoff` | `""` | `nullable\|date_format:H:i`; must be later than shift start + grace, else 422 "The check-in cut-off must be after the shift start and grace period." |
| `office_location` | `""` | `nullable\|string\|max:2000`; coordinates or a Google Maps link; stored as `"lat, lng"` |
| `office_radius_m` | `150` | `integer\|min:20\|max:5000` |
| `work_hours_per_day` | `8` | `numeric\|min:1\|max:24` |
| `points_enabled` | `false` | `boolean`; switching it on with an empty `points_from` sets `points_from` to today |
| `late_penalty` | `0` | `numeric\|min:0\|max:100000` |
| `absence_penalty_mode` | `"day"` | `in:day,fixed` |
| `absence_penalty` | `0` | `numeric\|min:0\|max:1000000` |
| `penalty_cap_days` | `5` | `integer\|min:0\|max:31` |
| `reward_target` | `0` | `integer\|min:0\|max:31` |
| `reward_amount` | `0` | `numeric\|min:0\|max:1000000` |
| `reward_clean_only` | `true` | `boolean` |
| `points_from` | `""` | `nullable\|date_format:Y-m-d` |
| `record_scoping` | `true` | `boolean` |
| `attachment_max_kb` | `10240` | `integer\|min:256\|max:512000` |
| `session_timeout_minutes` | `120` | `integer\|min:15\|max:1440` |
| `app_min_version` | `""` | `nullable\|string\|max:20` + must match `/^\d+(\.\d+){0,3}$/` (empty clears it) |
| `app_latest_version` | `""` | same as `app_min_version` |
| `app_android_url` | `""` | `nullable\|string\|max:500` + must be an `https://` URL |
| `app_ios_url` | `""` | same as `app_android_url` |
| `ads_lead_owner` | `""` | `nullable\|string\|size:26\|exists:employees,id` (not deleted) |

The four `app_*` keys are what drive the forced-update block of `GET /app/config` (§3).

### 14.3 Data exchange

**`GET /admin/export`** (`:173-200`) — whole-workspace JSON export
- Permission: `abort_unless($user->isSuper() || Permissions::canModule($user, 'export', 'admin'), 403)`.
- `200` streamed download, `Content-Type: application/json`,
  `Content-Disposition: attachment; filename=findo-erp-export-YYYYMMDD-His.json`, body
  `{ "version": 1, "exported_at": ISO8601, "data": { "<type>": Record[] } }` — every entity the
  caller may view, scoped like normal lists.
- Side effects: audit `export` in `admin`. Web:
  `resources/js/features/admin/exchange-page.tsx:109` (`window.location.assign`).

**`POST /admin/import/{type}`** (`:207-222`) — CSV / Excel import
- `{type}` is **not** constrained by the router; `abort_unless(Catalog::has($type) && !readonly, 404)`.
  Permission: `abort_unless(Permissions::access($user, 'create', $type) === 'all', 403)`.
- `multipart/form-data`: `file` `required|file|max:10240|extensions:csv,txt,xlsx`;
  `skip_existing` `sometimes|boolean` (default true); `default_owner`
  `sometimes|nullable|string|size:26`.
- Synchronous (server time limit raised to 300 s), at most 5000 rows.
- `200` (`app/Erp/Import/RecordImport.php:206-218`):
  `{ created: int, skipped: int, failed: int, accounts: int, reassigned: int, kept: […],
  errors: […], warnings: […], columns: [ { header, field } ], ignored: […], invites: […] }` —
  the element shapes of `kept`, `errors`, `warnings`, `ignored` and `invites` are **not
  determined**.
- 422 on `file` / `default_owner` (empty file, no name column, too many rows, unreadable file,
  a role column without the right to create accounts).
- Side effects: records created through the normal rules; one summary notification per owner;
  audit `import`. Web: `exchange-page.tsx:229` (300 s client timeout).

**`POST /admin/import-jira`** (`:225-242`)
- Permission: `abort_unless(Permissions::access($user, 'create', 'tasks') === 'all', 403)`.
- `multipart/form-data`: `file` `required|file|max:20480|extensions:csv,txt,xlsx`; `commit`
  `sometimes|boolean`; `mapping` `sometimes|nullable|json` — a JSON **string**:
  `{ projects: {jiraKey: projectId}, people: {name: employeeId}, statuses: {name: int}, fallback_owner: employeeId }`.
  At most 20000 rows.
- Without `commit` → preview, `200` (`app/Erp/Import/JiraImport.php:100-108`):
  `{ total, already, projects: [{key, name, issues, suggested}], people: [{name, issues, suggested}],
  statuses: [{name, issues, stage}], types: {<issue type>: count}, unassigned }`.
- With `commit` → `200` (`:220-227`):
  `{ created, skipped, failed, reassigned, sprints, errors: [ { line, errors: {field: [msg]} } ] }`
  (`errors` ≤ 100).
- 422 `file` when it is not a Jira export. Side effects (commit only): tasks and sprints
  created; audit `import` on `tasks`. Web: `exchange-page.tsx:606`.

### 14.4 Accounts and invitations

**`GET /admin/invitations`** (`:289-306`)
- Permission: `abort_unless(Permissions::access($user, 'edit', 'users') === 'all', 403)`.
- `200 { "data": [ { id, code, name, email, role, phone: string | null, created_at } ], "mail": bool }`
  — up to 500 active accounts that have never signed in; Super Admin accounts are hidden from
  non-supers. `mail` = a real mailer is configured (`mail.default` is neither `log` nor `array`).
- Web: `resources/js/features/admin/invite-links.tsx:142`.

**`POST /admin/users/{id}/invite`** (`:309-325`, `throttle:30,1`)
- Permission: as above, plus `abort_if($account->isSuper() && ! $user->isSuper(), 403)`;
  unknown id → 404.
- No body. 422 `account`: "This account is suspended." / "This person has already signed in…".
- `200 { "invite_url": string, "invite_sent": bool }`. The URL is the **web** page
  `/reset-password/<token>?email=…&invite=1`, valid 7 days by default; any earlier link stops
  working (`app/Erp/Hooks/UserHooks.php:60-76`). An email is sent only when a real mailer is
  configured.
- Side effects: a new invitation token; audit `invite` on `users`. Web: `invite-links.tsx:148`.
- Mobile relevance: an invited employee completes the invitation in a browser, or through
  `POST /auth/reset-password` (§2) if the app handles that link.

**`GET /admin/employees/{id}/account`** (`:245-251`)
- Permission: `abort_unless(Permissions::access($request->user(), 'view', 'users') === 'all', 403)`;
  unknown employee → 404.
- `200 { "account": { id, email, role, active: bool, activated: bool } | null }`.
- Web: `resources/js/components/records/record-form.tsx:181`.

**`PUT /admin/employees/{id}/account`** (`:257-264`)
- Body: `role` `required|in:<all role keys, including super>`.
- Permission (inside `app/Erp/EmployeeAccounts.php:83-88`): `access(edit|create, users) === 'all'`,
  else 403 "You do not have permission to change this record."
- 422: changing your own role; the employee has no email; the email belongs to another
  employee's account; granting `super` without being Super Admin.
- `200 { "account": {…}, "invite_url"?: string, "invite_sent"?: bool, "linked"?: true, "restored"?: true }`.
- Side effects: creates, links, restores or re-roles the user account of that employee and may
  issue an invitation.
- No web call site for the PUT was found in `resources/js`.

### 14.5 Backups (`:327-351`, `app/Erp/Backup.php`)

All three: `abort_unless($request->user()->isSuper(), 403)` — empty message.

- **`GET /admin/backups`** → `200 { "data": [ { name, size: int /* bytes */, created_at: ISO8601 } ] }`,
  newest first. Web: `exchange-page.tsx:836`.
- **`POST /admin/backups`** → runs `mysqldump` **synchronously** (up to 600 s) and returns
  `200 { "data": { name, size, created_at } }`. A 500 follows when the database is not
  MySQL/MariaDB or the dump fails **[I]**. Keeps the newest 14 by default. Audit `backup`.
  Web: `exchange-page.tsx:841`.
- **`GET /admin/backups/{name}`** (`name` matches `[A-Za-z0-9._-]+` at the router) → streamed
  `.sql.gz` download; 404 unless the name matches `findo-erp-YYYYMMDD-HHMMSS.sql.gz` and the file
  exists. Audit `backup-download` — written **before** the name is validated
  (`SystemController.php:348-350`, §19). Web: `exchange-page.tsx:937` (plain link).

### 14.6 Where the file downloads live

| What | Endpoint | Format |
|---|---|---|
| Per-entity list export | `GET /records/{type}/export` (§4.10) | CSV |
| Whole-workspace export | `GET /admin/export` | JSON |
| Database backup | `GET /admin/backups/{name}` | `.sql.gz` |
| Import | `POST /admin/import/{type}`, `POST /admin/import-jira` | `.csv`, `.txt`, `.xlsx` upload |

Dashboards, ads, attendance points and the inbox have **no** export endpoint. All downloads are
plain authenticated GETs, so a Bearer client can fetch them with the header.

## 15. Provider webhooks and non-API web routes

### 15.1 Meta webhooks (`app/Http/Controllers/Api/MetaWebhookController.php`)

Server-to-server; **never called by a client app**. Mobile: **No**. Six routes — `GET` and
`POST` for each of `whatsapp`, `facebook`, `instagram` (`routes/api.php:150-153`).

**`GET /api/v1/webhooks/{whatsapp|facebook|instagram}`** (`:17-24`)
- Public, **no throttle at all**. Query: `hub_mode=subscribe`, `hub_verify_token`,
  `hub_challenge`.
- `200 text/plain` with the challenge as the body when the token matches the provider's
  configured verify token; otherwise 403.

**`POST /api/v1/webhooks/{whatsapp|facebook|instagram}`** (`:26-44`, `throttle:120,1`)
- Public. Header `X-Hub-Signature-256: sha256=<HMAC-SHA256 of the raw body with that provider's
  app secret>`; an unset secret or a mismatch → 403
  (`abort_unless($secret !== '' && hash_equals($hash, …), 403)`).
- `200 { "ok": true }`.
- Side effects: creates or reopens conversations and inbound messages, deduplicated by the
  provider message id (`app/Erp/Messaging/InboundMessages.php:20-77`); a new WhatsApp thread is
  linked to the client whose phone ends with the same 9 digits; WhatsApp status callbacks
  advance an outbound message's `delivery_status` (`sent` → `delivered` → `read`, or `failed`).
  No notification and no push is produced (§10.4).
- Set-up: `docs/omnichannel.md`.

### 15.2 Web routes (`routes/web.php`, `web` middleware group: cookies + session + CSRF)

| Method & path | Purpose | Usable with Bearer |
|---|---|---|
| `GET /ads/connect/{platform}`, `GET /ads/callback/{platform}` | ad-platform OAuth (§12.6) | no |
| `GET /integrations/google-drive/connect`, `…/callback` | Google Drive OAuth (§13) | no (browser flow) |
| `GET /attachments/{id}` | file by its own link (§7.3) | **yes** |
| `GET /{path?}` (route name `spa`) | the React single-page app — `Route::view('/{path?}', 'app')` | n/a |

- **SPA catch-all** (`web.php:25-27`): matches every path **except** those starting with
  `api/`, `sanctum/`, `storage/`, `ads/connect/`, `ads/callback/`,
  `integrations/google-drive/`, the exact path `up`, and `attachments/<26 chars of [0-9a-z]>`.
  It answers `200 text/html` for anything else. Consequences for a mobile client:
  - a mistyped host-relative URL that is not under `/api/` returns **HTML with status 200**, not
    a JSON 404 — always check `Content-Type` before decoding;
  - `/attachments/<id>` with an id that is not exactly 26 lowercase characters (an upper-cased
    ULID, for instance) falls through to the SPA page instead of the file;
  - the web deep links the API hands out — `/reset-password/<token>?email=…` (password reset and
    invitations) and the `route` strings in dashboards — are SPA pages.
- **`GET /up`** — the framework health route (`bootstrap/app.php:20`); answers 200 when the
  application boots **[I]**. Not under `/api/v1`, no auth. Usable as a liveness probe; it says
  nothing about the database or the queue.
- **`GET /sanctum/csrf-cookie`** — registered by the Sanctum package, not by a route file
  **[I]**. Cookie clients only; the SPA uses `GET /api/v1/auth/csrf` instead.

## 16. Complete route inventory **[V]**

Every route declared in `routes/api.php` (90) and `routes/web.php` (6) at commit `c788075`,
each exactly once, in declaration order.

- Paths in rows 1–90 are relative to `/api/v1`; rows 91–96 are relative to the site root.
- **PUB** = no authentication. **AUTH** = `auth:sanctum` + `active` + `throttle:api` (240/min per
  user, `routes/api.php:44`). `+N/min` = an additional `throttle:N,1` (shared counter, §1.3).
- Controllers live in `app/Http/Controllers/Api/` unless a different path is shown.
- Path constraints: `{type}` in `/records/{type}` = the 70 catalog keys; `{platform}` =
  `meta|tiktok|google|snap|linkedin`; `{section}` = `[a-z]+`; `/me/devices/{id}` = digits;
  `{page}` = digits; backup `{name}` = `[A-Za-z0-9._-]+`; web `/attachments/{id}` =
  `[0-9a-z]{26}`; web `{platform}` = `tiktok|linkedin`. `{type}` in `/admin/import/{type}` is
  **not** constrained by the router.

| # | Method | Path | Middleware | Controller@method | § | Mobile |
|---|---|---|---|---|---|---|
| 1 | POST | `/auth/login` | PUB, 10/min | `AuthController@login` | §2 | No |
| 2 | POST | `/auth/token` | PUB, 10/min | `AuthController@token` | §2 | Core |
| 3 | POST | `/auth/forgot-password` | PUB, 10/min | `AuthController@forgot` | §2 | Core |
| 4 | POST | `/auth/reset-password` | PUB, 10/min | `AuthController@reset` | §2 | Later |
| 5 | GET | `/auth/csrf` | PUB, 60/min | closure (`routes/api.php:39`) | §2 | No |
| 6 | GET | `/app/config` | PUB, 60/min | `AppController@config` | §3 | Core |
| 7 | POST | `/auth/logout` | AUTH | `AuthController@logout` | §2 | Core |
| 8 | GET | `/me` | AUTH | `AuthController@me` | §2 | Core |
| 9 | PATCH | `/me/preferences` | AUTH | `AuthController@preferences` | §2 | Core |
| 10 | PUT | `/me/password` | AUTH | `AuthController@password` | §2 | Core |
| 11 | GET | `/me/devices` | AUTH | `AuthController@devices` | §2 | Core |
| 12 | DELETE | `/me/devices/{id}` | AUTH | `AuthController@revokeDevice` | §2 | Core |
| 13 | POST | `/me/push-devices` | AUTH +30/min | `AppController@registerPush` | §2 | Core |
| 14 | DELETE | `/me/push-devices` | AUTH | `AppController@forgetPush` | §2 | Core |
| 15 | GET | `/catalog` | AUTH | `AppController@catalog` | §3 | Core |
| 16 | GET | `/home` | AUTH | `WorkspaceController@home` | §6.1 | Core |
| 17 | POST | `/bookmarks/toggle` | AUTH | `WorkspaceController@bookmark` | §6.6 | Later |
| 18 | GET | `/search` | AUTH | `WorkspaceController@search` | §6.3 | Core |
| 19 | POST | `/assistant` | AUTH | `WorkspaceController@assistant` | §6.7 | Later |
| 20 | GET | `/approvals` | AUTH | `WorkspaceController@approvals` | §6.4 | Core |
| 21 | GET | `/calendar` | AUTH | `WorkspaceController@calendar` | §6.5 | Later |
| 22 | GET | `/counts` | AUTH | `WorkspaceController@counts` | §6.2 | Core |
| 23 | POST | `/notifications/read-all` | AUTH | `RecordController@readAll` | §4.11 | Core |
| 24 | GET | `/dashboards/{section}` | AUTH | `DashboardController@show` | §9.1 | Later |
| 25 | GET | `/insights/costing` | AUTH | `InsightController@costing` | §9.5 | No |
| 26 | GET | `/insights/portal/{client}` | AUTH | `InsightController@portal` | §9.3 | Later |
| 27 | GET | `/insights/org` | AUTH | `InsightController@org` | §9.4 | Later |
| 28 | GET | `/insights/capacity` | AUTH | `InsightController@capacity` | §9.6 | No |
| 29 | GET | `/insights/project/{project}` | AUTH | `InsightController@project` | §9.2 | Later |
| 30 | GET | `/attendance/today` | AUTH | `AttendanceController@today` | §5 | Core |
| 31 | POST | `/attendance/punch` | AUTH +20/min | `AttendanceController@punch` | §5 | Core |
| 32 | GET | `/attendance/board` | AUTH | `AttendanceController@board` | §5 | Later |
| 33 | GET | `/attendance/points` | AUTH | `DisciplineController@team` | §8.1 | Later |
| 34 | GET | `/attendance/points/{employee}` | AUTH | `DisciplineController@employee` | §8.2 | Core |
| 35 | POST | `/attendance/adjustments` | AUTH +60/min | `DisciplineController@adjust` | §8.3 | Later |
| 36 | DELETE | `/attendance/adjustments/{id}` | AUTH | `DisciplineController@revoke` | §8.4 | Later |
| 37 | GET | `/ads/{platform}` | AUTH | `AdsController@overview` | §12.1 | No ¹ |
| 38 | POST | `/ads/{platform}/sync` | AUTH +6/min | `AdsController@sync` | §12.3 | No |
| 39 | POST | `/ads/{platform}/campaigns` | AUTH +20/min | `AdsController@create` | §12.4 | No |
| 40 | GET | `/ads/{platform}/assets` | AUTH | `AdsController@assets` | §12.4 | No |
| 41 | GET | `/ads/{platform}/locations` | AUTH +60/min | `AdsController@locations` | §12.4 | No |
| 42 | GET | `/ads/{platform}/targeting` | AUTH +60/min | `AdsController@targeting` | §12.4 | No |
| 43 | GET | `/ads/{platform}/languages` | AUTH +60/min | `AdsController@languages` | §12.4 | No |
| 44 | GET | `/ads/{platform}/pages/{page}/posts` | AUTH | `AdsController@pagePosts` | §12.4 | No |
| 45 | GET | `/ads/{platform}/pages/{page}/forms` | AUTH | `AdsController@leadForms` | §12.4 | No |
| 46 | DELETE | `/ads/campaigns/{id}` | AUTH +20/min | `AdsController@destroy` | §12.3 | No |
| 47 | DELETE | `/ads/{platform}/connection` | AUTH | `AdsController@disconnect` | §12.3 | No |
| 48 | GET | `/ads/geocode` | AUTH +60/min | `AdsController@geocode` | §12.4 | No |
| 49 | GET | `/ads/campaigns/{id}/crm` | AUTH | `AdsController@crm` | §12.2 | No ¹ |
| 50 | PATCH | `/ads/campaigns/{id}` | AUTH +30/min | `AdsController@update` | §12.3 | No |
| 51 | PATCH | `/ads/accounts/{id}` | AUTH | `AdsController@account` — **method does not exist** | §12.5 | No |
| 52 | GET | `/inbox/threads` | AUTH | `InboxController@threads` | §10.1 | Later |
| 53 | GET | `/inbox/threads/{conversation}` | AUTH | `InboxController@thread` | §10.2 | Later |
| 54 | POST | `/inbox/threads/{conversation}/messages` | AUTH +30/min | `InboxController@send` | §10.3 | Later |
| 55 | PUT | `/workflows/{workflow}/graph` | AUTH | `WorkflowController@graph` | §11.1 | No |
| 56 | POST | `/workflows/{workflow}/runs` | AUTH +20/min | `WorkflowController@run` | §11.2 | No |
| 57 | GET | `/admin/google-drive` | AUTH | `app/Http/Controllers/GoogleDriveController@status` | §13 | No |
| 58 | PUT | `/admin/google-drive` | AUTH +10/min | `app/Http/Controllers/GoogleDriveController@update` | §13 | No |
| 59 | GET | `/admin/permissions` | AUTH | `SystemController@permissions` | §14.1 | No |
| 60 | PUT | `/admin/permissions` | AUTH | `SystemController@setPermission` | §14.1 | No |
| 61 | GET | `/admin/settings` | AUTH | `SystemController@settings` | §14.2 | No |
| 62 | PUT | `/admin/settings` | AUTH | `SystemController@saveSettings` | §14.2 | No |
| 63 | GET | `/admin/export` | AUTH | `SystemController@export` | §14.3 | No |
| 64 | POST | `/admin/import/{type}` | AUTH | `SystemController@import` | §14.3 | No |
| 65 | POST | `/admin/import-jira` | AUTH | `SystemController@importJira` | §14.3 | No |
| 66 | GET | `/admin/invitations` | AUTH | `SystemController@invitations` | §14.4 | No |
| 67 | GET | `/admin/employees/{id}/account` | AUTH | `SystemController@employeeAccount` | §14.4 | No |
| 68 | PUT | `/admin/employees/{id}/account` | AUTH | `SystemController@saveEmployeeAccount` | §14.4 | No |
| 69 | POST | `/admin/users/{id}/invite` | AUTH +30/min | `SystemController@invite` | §14.4 | No |
| 70 | GET | `/admin/backups` | AUTH | `SystemController@backups` | §14.5 | No |
| 71 | POST | `/admin/backups` | AUTH | `SystemController@createBackup` | §14.5 | No |
| 72 | GET | `/admin/backups/{name}` | AUTH | `SystemController@downloadBackup` | §14.5 | No |
| 73 | POST | `/attachments` | AUTH +30/min | `AttachmentController@store` | §7.1 | Core |
| 74 | GET | `/attachments/{id}` | AUTH | `AttachmentController@show` | §7.3 | Core |
| 75 | GET | `/records/{type}` | AUTH | `RecordController@index` | §4.1 | Core |
| 76 | POST | `/records/{type}` | AUTH | `RecordController@store` | §4.3 | Core |
| 77 | GET | `/records/{type}/export` | AUTH | `RecordController@export` | §4.10 | Later |
| 78 | GET | `/records/{type}/options` | AUTH | `RecordController@options` | §4.9 | Core |
| 79 | GET | `/records/{type}/{id}` | AUTH | `RecordController@show` | §4.2 | Core |
| 80 | PATCH | `/records/{type}/{id}` | AUTH | `RecordController@update` | §4.4 | Core |
| 81 | DELETE | `/records/{type}/{id}` | AUTH | `RecordController@destroy` | §4.5 | Core |
| 82 | POST | `/records/{type}/{id}/transition` | AUTH | `RecordController@transition` | §4.6 | Core |
| 83 | POST | `/records/{type}/{id}/decision` | AUTH | `RecordController@decide` | §4.7 | Core |
| 84 | POST | `/records/{type}/{id}/comments` | AUTH | `RecordController@comment` | §4.8 | Core |
| 85 | GET | `/webhooks/whatsapp` | PUB, no throttle | `MetaWebhookController@verify` | §15.1 | No |
| 86 | POST | `/webhooks/whatsapp` | PUB, 120/min | `MetaWebhookController@receive` | §15.1 | No |
| 87 | GET | `/webhooks/facebook` | PUB, no throttle | `MetaWebhookController@verify` | §15.1 | No |
| 88 | POST | `/webhooks/facebook` | PUB, 120/min | `MetaWebhookController@receive` | §15.1 | No |
| 89 | GET | `/webhooks/instagram` | PUB, no throttle | `MetaWebhookController@verify` | §15.1 | No |
| 90 | POST | `/webhooks/instagram` | PUB, 120/min | `MetaWebhookController@receive` | §15.1 | No |
| 91 | GET | *(web)* `/ads/connect/{platform}` | `web`, 10/min; auth checked in the controller | `app/Http/Controllers/AdConnectController@connect` | §12.6 | No |
| 92 | GET | *(web)* `/ads/callback/{platform}` | `web`, 10/min; auth checked in the controller | `app/Http/Controllers/AdConnectController@callback` | §12.6 | No |
| 93 | GET | *(web)* `/integrations/google-drive/connect` | `web`, `auth:sanctum`, `active`, 10/min | `app/Http/Controllers/GoogleDriveController@connect` | §13 | No |
| 94 | GET | *(web)* `/integrations/google-drive/callback` | `web`, `auth:sanctum`, `active`, 10/min | `app/Http/Controllers/GoogleDriveController@callback` | §13 | No |
| 95 | GET | *(web)* `/attachments/{id}` | `web`, `auth:sanctum`, `active`, 120/min | `AttachmentController@show` (route name `attachments.file`) | §7.3 | Core |
| 96 | GET | *(web)* `/{path?}` | `web` | `Route::view(…, 'app')` — the React SPA (route name `spa`) | §15.2 | No |

¹ Read-only views; the only ads routes that could move to "Later" (§12).

**Totals.** 96 declared routes = **90 API** (6 public auth/bootstrap + 78 authenticated + 6
webhook) **+ 6 web**. By classification: **Core 32 · Later 16 · No 48**. By method: GET 53 ·
POST 27 · PUT 6 · PATCH 4 · DELETE 6. The row count was checked mechanically against the
`Route::` declarations of both files (the webhook loop at `routes/api.php:150-153` declares two
routes for each of three providers).

Not declared in the two route files, so not counted: the framework health route `GET /up`
(`bootstrap/app.php:20`) and Sanctum's `GET /sanctum/csrf-cookie` **[I]** (§15.2).

## 17. OpenAPI coverage

(The document header refers to this topic as "§12"; this section is the one meant.)

`docs/openapi.json` **[V]** — OpenAPI **3.1.0**, one security scheme
(`bearer`: `type: http`, `scheme: bearer`, "The token from POST /auth/token."), **28 paths /
32 operations / 152 component schemas**. It is generated from the catalog by
`php artisan erp:openapi {--server=} {--output=docs/openapi.json}`
(`app/Console/Commands/ApiDocs.php:16`), not written by hand — regenerate it rather than edit it.

**Covered — 32 operations:**

| Area | Operations |
|---|---|
| Auth | `POST /auth/token`, `POST /auth/logout`, `POST /auth/forgot-password` |
| Bootstrap | `GET /app/config`, `GET /catalog` |
| Account | `GET /me`, `PATCH /me/preferences`, `PUT /me/password`, `GET /me/devices`, `DELETE /me/devices/{id}`, `POST /me/push-devices`, `DELETE /me/push-devices` |
| Workspace | `GET /home`, `GET /counts`, `GET /search`, `GET /approvals`, `GET /calendar`, `POST /notifications/read-all` |
| Attendance | `GET /attendance/today`, `POST /attendance/punch`, `GET /attendance/points/{employee}` |
| Records (9) | `GET` + `POST /records/{type}`, `GET /records/{type}/options`, `GET` + `PATCH` + `DELETE /records/{type}/{id}`, `POST …/transition`, `POST …/decision`, `POST …/comments` |
| Files | `POST /attachments`, `GET /attachments/{id}` |

**Not covered — 58 API routes** (this document is the only written contract for them):

| Area | Routes | Count |
|---|---|---|
| Auth (web) | `POST /auth/login`, `POST /auth/reset-password`, `GET /auth/csrf` | 3 |
| Workspace | `POST /bookmarks/toggle`, `POST /assistant` | 2 |
| Dashboards | `GET /dashboards/{section}` | 1 |
| Insights | `costing`, `portal/{client}`, `org`, `capacity`, `project/{project}` | 5 |
| Attendance | `GET /attendance/board`, `GET /attendance/points`, `POST /attendance/adjustments`, `DELETE /attendance/adjustments/{id}` | 4 |
| Ads | all of §12 | 15 |
| Inbox | all of §10 | 3 |
| AI workflows | all of §11 | 2 |
| Google Drive | `GET` + `PUT /admin/google-drive` | 2 |
| Administration | all of §14 | 14 |
| Records | `GET /records/{type}/export` | 1 |
| Webhooks | all of §15.1 | 6 |

The six web routes (§15.2) are outside the spec as well, including `GET /attachments/{id}` at
the site root — the URL that `Attachment.url` actually contains.

**Practical consequences [R].** Generate Dart models from the spec only for the covered core,
and even there treat this document as the tie-breaker (the spec was not compared field by field
with the controllers — **[?]**). `Core` routes missing from the spec: none of the API routes;
only the web file route `GET /attachments/{id}` (row 95 of §16). `Later` routes
missing from it: bookmarks, assistant, dashboards, insights, board, team points and
adjustments, inbox, CSV export, password reset.

**The copies next to the Flutter project are stale [V].** `openapi.json` and `mobile-api.md` in
the parent folder of this project (`FindoGroup ERP/`) are older than the repository's
`docs/openapi.json` and `docs/mobile-api.md`:

- `openapi.json`: the repository version has the same 28 paths but 152 schemas instead of 150 —
  it adds `Record_budgetChanges` and `Input_budgetChanges` — and 32 of the shared schemas differ.
- `mobile-api.md`: the local copy still submits a leave request with
  `POST /records/leave/{id}/transition { "status": 1 }`; the repository version corrects the
  flow to sending `"status": 1` on create, or
  `PATCH /records/leave/{id} { "status": 1, "lock_version": n }` for a saved draft — which
  matches §4.6 (leave has no `transitions`, so `/transition` answers 404).

Use the repository versions, and note that even the repository's `mobile-api.md` is out of date
in the places listed in §19.

## 18. Scheduled jobs that affect clients (`routes/console.php`)

| Schedule | Job | What a client sees |
|---|---|---|
| daily 08:30 | `erp:reminders` (`:57-79`) | an "Overdue · <name>" in-app notification (+ push) to the owner of overdue tasks, tickets, activities and milestones; at most one per record per day. Uses a stale "done" threshold for tasks (§19) |
| daily 08:00 | `erp:digest` (`:104-107`, `app/Erp/Digest.php`) | a morning **email** (overdue, due today, approvals waiting); working days only; only when a real mailer is set and the person has not switched off `preferences.emailDigest` |
| daily 02:00 | `erp:backup` (`:80`) | a new entry in `GET /admin/backups` |
| daily | purge of `idempotency_keys` older than 2 days (`:81`) | an `Idempotency-Key` stops deduplicating after 2 days |
| every 6 h | `auth:clear-resets invites` (`:83`) | expired invitation tokens are removed; an old invite link stops working |
| hourly | ad sync, last 7 days — Meta when configured, TikTok and LinkedIn when connected (`:85-96`) | `GET /ads/{platform}` figures refresh; a campaign's `lock_version` may change underneath an open edit |
| every 10 min | Meta lead-form sync (`:98-102`, `app/Erp/Ads/LeadSync.php`) | new `leads` records; the leads owner gets a "New lead from Meta" notification (+ push) for leads newer than 6 h |

**Queue-backed work [V]** — needs a running queue worker (connection `database` by default):
workflow runs (`RunWorkflow`), push delivery (`SendPush`: 3 tries, back-off 30 s / 120 s,
skipped when the notification was already read), Drive folder sync and trash jobs, work-alert
emails. `docs/mobile-api.md:195` states that pushes go out within a minute.

**Push payload [V]** (`app/Jobs/SendPush.php:29-33`): `notification.title` = the app name,
`notification.body` = the notification text, `data = { notification_id, type, id }` — `type` +
`id` address the target record (`GET /records/{type}/{id}`).

None of these jobs can be triggered or observed through an API endpoint, apart from
`POST /admin/backups` and `POST /ads/{platform}/sync`, which run the same work on demand.

## 19. Inconsistencies between documentation and code that affect a mobile client

Each item is marked **[V]** (the code or document fact was read) or **[I]** (the runtime
consequence is deduced, not executed).

| # | Finding | Mark | What to do |
|---|---|---|---|
| 1 | `docs/mobile-api.md:136-143` lists **tasks as 8 stages (0–7)** and **design/video requests as 7 (0–6)**, and suggests `status=0,1,…,6` filters. The catalog (`resources/erp/catalog.json`) now has tasks = Not started / In progress / Completed (**0–2**) and `creative` / `videos` = Not started / In progress / In review / Completed (**0–3**) | **[V]** | never hard-code stage numbers; read `catalog.stages` and `abilities.transitions` |
| 2 | Server code still uses the old thresholds: `routes/console.php:61` (tasks open while `status < 7`), `DashboardController.php:73` (`status != 7`) and `:82` (`status < 6`), `app/Erp/MyWork.php:14` (`DELIVERED = 6`), `app/Erp/Metrics.php:176, 227`. Up to date: `WorkspaceController.php:30` (`status != 2`), `ProjectManagerDashboard.php`, `Digest.php:15` | **[V]** | — |
| 2a | Consequence: completed tasks with a past due date keep producing "Overdue" notifications and pushes; `GET /home?collection=requests`, the `workspace` / `am` dashboard attention lists and some KPIs include finished work | **[I]** | filter `status` client-side where it matters; report to the backend owner |
| 3 | Many 403 (and some 404) responses carry an **empty `message`** — bare `abort_unless(…, 403)` in `WorkspaceController` (calendar), `DisciplineController` (team, adjust, revoke), `InboxController` (threads), `InsightController` (capacity), `WorkflowController`, `SystemController` (admin helper, import, invitations, backups), `GoogleDriveController` | **[V]** call sites · **[I]** rendered body | local fallback text per status (§1.2) |
| 4 | Un-named `throttle:N,1` limits share one counter per user / per IP; `docs/mobile-api.md` §8 presents "sign-in 10, check-in 20, uploads 30 a minute" as independent budgets | **[I]** | §1.3; verify on staging |
| 5 | `docs/mobile-api.md:22` documents `Idempotency-Key` for the punch only; `POST /inbox/threads/{id}/messages` honours it too, and nothing else does. This confirms the "attendance punches (and message sends)" assumption made in `AUTHENTICATION_AND_SECURITY.md` — for **inbox** message sends only, not for record comments | **[V]** | §1.1, §10.3 |
| 6 | `POST /inbox/threads/{id}/messages` answers **201 even when the provider rejected the message**; success is in `delivery.status` | **[V]** | §10.3 |
| 7 | `GET /admin/settings` and `GET /insights/org` have **no permission check** beyond sign-in | **[V]** | do not treat their data as role-restricted; report to the backend owner (§14, §9.4) |
| 8 | `PATCH /ads/accounts/{id}` is routed to `AdsController::account`, which does not exist; the web app calls it | **[V]** route + grep · **[I]** 500 at runtime | §12.5 |
| 9 | `POST /ads/{platform}/sync` requires only `view` on campaigns although it writes data | **[V]** | — |
| 10 | `GET /admin/backups/{name}` writes its audit entry before validating the file name (`SystemController.php:348-350`), so a 404 request is still audited | **[V]** | — |
| 11 | `docs/mobile-api.md:200` says uploads accept "pdf, images, office files, zip" with a 10 MB default; the code also accepts video and audio (§7.1), and the live limit is whatever `GET /app/config → attachment_max_kb` reports | **[V]** | read the limit from `/app/config` |
| 12 | `Attachment.url` is the **web** route `/attachments/{id}`, not `/api/v1/attachments/{id}`; both accept the Bearer token. `docs/mobile-api.md:113` only mentions the API path | **[V]** | §7.3 — send the header to whichever URL the payload contains |
| 13 | `docs/openapi.json` covers 32 of the 90 API routes, and the copies of `openapi.json` / `mobile-api.md` beside the Flutter project are older than the repository's | **[V]** | §17 |
| 14 | The 429 renderer is commented "answer in the person's language", but throttling runs before the locale middleware, so the text follows the server default locale; `"Unauthenticated."` is never translated | **[I]** | rely on status codes and `Retry-After` |
| 15 | Success statuses are not uniform: `POST /attendance/adjustments` → 200 (not 201); `DELETE /attendance/adjustments/{id}` → 200 `{ok: true}` while other deletes → 204; `POST /workflows/{id}/runs` → 202; `PATCH /ads/campaigns/{id}` → 200 or 202 | **[V]** | accept any 2xx and branch on the body |
| 16 | Empty maps are encoded as `[]` (§1); `GET /calendar?employee=` omits `refs` entirely; the `pm` dashboard has a different shape from every other section | **[V]** | tolerant parsers |
| 17 | `GET /home` accepts `collection=requests`, but `PATCH /me/preferences` only stores `projects|tasks|approvals` as `homeCollection` | **[V]** | pass the query parameter explicitly |
| 18 | `GET /attendance/points → totals.green` is the sum of the rows' `points`, not of their `green` days (`DisciplineController.php:37`) | **[V]** | label it "points" |
| 19 | Uploads that are never attached to a record stay on the server — no cleanup job was found | **[V]** | avoid speculative uploads |
| 20 | No realtime transport exists, and inbound inbox messages raise no notification or push; only polling keeps an inbox fresh | **[V]** | §10.4 |
| 21 | List-type special endpoints have hard caps and no pagination or delta: inbox threads 200, thread messages 300, approvals 200, calendar 1000, search 24, costing 100, invitations 500 | **[V]** | use `GET /records/{type}` when paging is needed |

**Not verified in this pass [?]:** the element shapes of `kept` / `errors` / `warnings` /
`ignored` / `invites` in the import response (§14.3); the intended contract of
`PATCH /ads/accounts/{id}` (§12.5); the shared-counter behaviour of §1.3 and every item marked
**[I]** above, none of which was executed against a server; a field-by-field comparison of
`docs/openapi.json` with the controllers.

