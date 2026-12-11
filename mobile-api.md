# FindoGroup ERP — API for the mobile app

The mobile app uses the same API as the web app. This guide covers what the app needs:
how to sign in, how requests and errors look, and which endpoints serve each screen.
Every endpoint, with request and response schemas, is in [`openapi.json`](openapi.json)
(import it into Postman, Insomnia or Swagger Editor, or generate a client from it).

- **Base URL:** `https://erpnew.findosystem.com/api/v1`
- **Format:** JSON in and out. Ids are 26-character ULID strings. Dates are `YYYY-MM-DD`,
  timestamps ISO 8601 with offset, times `HH:MM` (company time zone: `Africa/Cairo`).
- **Languages:** Arabic (default) and English. Labels in the catalog come as `{ "ar": …, "en": … }`;
  server messages follow the `X-Locale` header.

## 1. Headers

| Header | When | Value |
| --- | --- | --- |
| `Accept` | always | `application/json` |
| `Authorization` | after sign-in | `Bearer <token>` |
| `X-Locale` | always | `ar` or `en` — language of messages and errors |
| `X-App-Version` | `GET /app/config` | installed version, e.g. `1.0.0` |
| `Idempotency-Key` | `POST /attendance/punch` | a UUID per tap, reused when retrying |

No cookies and no CSRF token: those are for the web app only.

## 2. Start-up

```
GET /app/config            ← every launch, before anything else (no token needed)
  └ app.update_required?   → block the app, open app.android_url / app.ios_url
GET /me                    ← when a token is stored; 401 → sign-in screen
GET /catalog               ← with If-None-Match: <saved ETag>; 304 → keep the cached copy
POST /me/push-devices      ← the Firebase token, after sign-in and whenever it refreshes
```

`/app/config` also returns the logo, the server time (use it instead of the phone's clock
for anything time-sensitive) and `push_enabled`. Admins set the minimum and latest versions
and the store links in **Settings → Mobile app**: older than the minimum is a forced update;
older than the latest is an optional one.

## 3. Sign-in

```http
POST /auth/token
{ "email": "ziad@example.com", "password": "…", "device_name": "Samsung S24" }

201 { "token": "12|Xy…", "token_type": "Bearer", "expires_at": "2027-02-17T09:00:00+02:00",
      "user": {…}, "permissions": {…}, "modules": […], "settings": {…} }
```

- Store the token in the Keychain / Android Keystore (encrypted storage), never in plain prefs.
- A token lasts 90 days. When any call answers **401**, delete the token and show sign-in.
- 5 wrong passwords for the same email lock it for a minute (the 422 message says how long).
- **Sign out:** `POST /auth/logout` ends this device's token and its push registration.
- **Forgot password:** `POST /auth/forgot-password { email }`. The email opens the web page to
  set a new password; then the person signs in to the app with it.
- **Change password:** `PUT /me/password` signs every *other* device out.
- **Devices:** `GET /me/devices` lists the phones signed in; `DELETE /me/devices/{id}` signs one out
  (a lost phone).
- New accounts get an invitation email (also handed over by WhatsApp) to set their first
  password on the web; after that they can sign in to the app.

`user` holds the account (role, language, theme) and its `employee` (id, code, name, department).
Keep `user.employee.id`: it is "me" in attendance, leave and ownership filters.

## 4. Errors

| Status | Meaning | What the app does |
| --- | --- | --- |
| 401 | not signed in, token expired or revoked, account suspended | go to sign-in |
| 403 | the account may not do this | hide the action; show `message` |
| 404 | the record is gone, or not visible to this account | go back, refresh the list |
| 409 | someone saved the record after you opened it | reload it, re-apply the change |
| 422 | invalid input | show `errors[field][0]` under each field, `message` otherwise |
| 429 | too many requests | wait `Retry-After` seconds |
| 503 | the server is being updated (a few minutes) | "Updating, try again shortly" + retry |

Every error body has `message` (already translated). 422 adds `errors`:

```json
{ "message": "The end date must be after the start date.",
  "errors": { "end": ["The end date must be after the start date."] } }
```

## 5. Records: one API for every screen

Tasks, design and video requests, leave, payslips, notifications, clients… are all *entities*
of the catalog, served by the same endpoints. `GET /catalog` describes each one: its `label`,
its `fields` (key, type, label, `ref` target), `required` fields, the `stages` of its `status`,
and the account's `permissions` (`view`/`create`/`edit`/`delete`/`approve` → `all` or `own`).

| Action | Request |
| --- | --- |
| list | `GET /records/{type}?q=&status=1,2&mine=1&filter[owner]=me&sort=due&dir=asc&page=1&per_page=20` |
| open | `GET /records/{type}/{id}` |
| create | `POST /records/{type}` with the fields |
| change | `PATCH /records/{type}/{id}` with the changed fields **and `lock_version`** |
| delete | `DELETE /records/{type}/{id}` |
| next stage | `POST /records/{type}/{id}/transition { "status": 3 }` |
| approve / reject | `POST /records/{type}/{id}/decision { "decision": "approve", "note": "…" }` |
| comment | `POST /records/{type}/{id}/comments { "body": "…" }` |
| picker | `GET /records/{type}/options?q=…` → up to 50 `{id, code, name, status}` |

- Lists return `{ data: [...], refs: {...}, meta: { total, page, per_page, last_page } }`.
  A `ref` field holds an id; its display name is in `refs[<entity>][<id>].name`.
- Lists are already narrowed to what the account may see: a designer only gets her own design
  requests, a developer his own tasks. `mine=1` narrows any list to the user's own records.
- `status` is a stage index; its label is `catalog.stages[entity.status][index]`. Enum fields
  (priority, leave type…) work the same way with `catalog.stages[field.enum]`.
- `GET /records/{type}/{id}` adds `abilities`: show Edit only when `abilities.edit`, offer only
  the stages in `abilities.transitions`, show Approve/Reject when `abilities.approve`.
- Files: upload with `POST /attachments` (multipart, field `file`), put the returned `id` in the
  record's file field. Download with `GET /attachments/{id}` and the bearer token.
- New records always start at stage 0; move them on with `transition`.

## 6. Screens

**Home** — `GET /home?collection=tasks` (developers), `collection=requests` (designers),
`collection=approvals` (managers). Badges: `GET /counts` → `{ notifications, approvals }`;
call it on resume and after a push arrives.

**Notifications** — `GET /records/notifications?status=0&sort=created_at` (unread first page).
Each one has `target_type` and `target_id`: open `GET /records/{target_type}/{target_id}`.
Mark one read: `PATCH /records/notifications/{id} { "status": 1, "lock_version": n }`.
All read: `POST /notifications/read-all`.

**My tasks (developers)** — `GET /records/tasks?status=0,1,2,3,4,5,6&sort=due&dir=asc`.
Stages: 0 Backlog · 1 To do · 2 In progress · 3 Code review · 4 Ready for QA · 5 QA failed ·
6 QA passed · 7 Done.

**My design / video requests** — `GET /records/creative` and `GET /records/videos`, open ones:
`status=0,1,2,3,4,5`. Stages: 0 Brief · 1 Assigned · 2 In design · 3 Internal review ·
4 Client review · 5 Approved · 6 Delivered. The work itself stays on the company drive:
the request's `link` field opens it.

**Attendance** — `GET /attendance/today` gives the open shift, `shift_start`, `late_after`,
`cutoff` and `geofence`. Check in or out:

```http
POST /attendance/punch
Idempotency-Key: 6f1c…
{ "action": "in", "lat": 30.0444, "lng": 31.2357, "accuracy": 18 }
```

When `geofence` is not null, ask for location permission and send a fresh fix with its
accuracy. A spot farther than the office radius (plus up to 50 m for GPS accuracy) is refused
with a 422 on `action` whose message says how far away the person is; being on the office
network also counts as being at the office.
Attendance points (when the company switches them on):
`GET /attendance/points/{user.employee.id}?month=2026-11`.

**Leave** — create a draft, then submit it for approval:

```http
POST /records/leave
{ "name": "Annual leave", "employee": "<user.employee.id>", "category": 0,
  "date": "2026-12-01", "end": "2026-12-03", "notes": "…" }
POST /records/leave/{id}/transition   { "status": 1 }
```

`category`: 0 Annual · 1 Casual · 2 Sick · 3 Unpaid · 4 Other. Stages: 0 Draft ·
1 Pending approval · 2 Approved · 3 Rejected. The 422 messages explain the rules (balance,
overlap, working days).

**Payslips** — `GET /records/payroll?status=2` lists the employee's own approved payslips.

**Approvals (managers)** — `GET /approvals`, then `POST /records/{type}/{id}/decision`.

## 7. Push notifications

Every in-app notification (a task or a request assigned to someone, an approval waiting…) is
also pushed to that person's phones through Firebase Cloud Messaging.

- **App:** add the Firebase SDK (Android `google-services.json`, iOS `GoogleService-Info.plist`
  from the same Firebase project), ask for notification permission, then
  `POST /me/push-devices { "token": "<FCM token>", "platform": "android" | "ios", "app_version": "1.0.0" }`
  after sign-in and on every token refresh. To turn pushes off on a phone:
  `DELETE /me/push-devices { "token": "…" }`.
- **Payload:** `notification.title` = "FindoGroup ERP", `notification.body` = the notification
  text, and `data` = `{ notification_id, type, id }`. On tap, open `GET /records/{type}/{id}`
  (and mark `notification_id` read).
- **Server (one-time):** in the Firebase console, *Project settings → Service accounts →
  Generate new private key*, and place the file on the server at
  `storage/app/private/firebase-service-account.json` (or set `FCM_CREDENTIALS` to its path).
  Until then pushes are off (`push_enabled: false`) and nothing else changes.
  Pushes go out within a minute (queue worker).

## 8. Limits

- 240 requests a minute per account; sign-in 10 a minute; check-in 20 a minute; uploads 30 a minute.
- Uploads: pdf, images, office files, zip; size limit in Settings (10 MB by default).
- Lists: `per_page` up to 500 (keep it at 20–50 on phones).

## 9. Keeping this up to date

`openapi.json` is generated from the catalog. After changing `resources/erp/catalog.json` or
the API, regenerate it:

```bash
php artisan erp:openapi --server=https://erpnew.findosystem.com/api/v1
```

Tests for the app-facing parts: `tests/Feature/MobileApiTest.php`.
