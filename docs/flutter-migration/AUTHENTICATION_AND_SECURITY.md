# Authentication and Security

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths below are relative to that repository.
>
> Legend — **[V]** verified in source or on the live site · **[I]** inferred · **[R]** recommendation ·
> **[?]** unresolved (see `OPEN_QUESTIONS.md`).

## 1. Headline finding

The brief describes the system as "Sanctum with session-cookie authentication" and asks whether
native authentication needs backend work. **It does not: the backend already ships a
purpose-built mobile sign-in.** **[V]**

- `POST /api/v1/auth/token` issues a per-device Sanctum personal access token
  (`app/Http/Controllers/Api/AuthController.php:48-66`).
- The route file states the split explicitly: web = session cookie, mobile = `Authorization: Bearer`
  (`routes/api.php:23-28`).
- The `personal_access_tokens` and `push_devices` tables exist
  (`database/migrations/2026_11_19_000100_mobile_app.php`).
- `tests/Feature/MobileApiTest.php` pins the behaviour (sign-in, revocation, catalog ETag, forced
  update, push).
- On the live site `GET https://erpnew.findosystem.com/api/v1/auth/token` answers **405**
  (route exists, wrong method) and `GET /api/v1/app/config` answers **200** — the mobile surface
  is deployed. **[V, probed 2026-12-01 without credentials]**

The README (`README.md:10`, `:127`) still says "Sanctum (session cookie)" only — it predates the
mobile work. Treat the README as outdated on this point.

## 2. The two authentication modes

| | Web SPA | Mobile app |
|---|---|---|
| Sign-in | `POST /auth/login` `{email, password, remember?}` | `POST /auth/token` `{email, password, device_name}` |
| Credential carried | `findogroup-erp-session` cookie (HttpOnly, Secure, SameSite=Lax) | `Authorization: Bearer <id>|<secret>` |
| CSRF | Required (`X-XSRF-TOKEN`; token also readable from `GET /auth/csrf`) | **Not used** |
| Lifetime | `session_timeout_minutes` setting, default 120 (`app/Models/Setting.php:35`, applied in `AppServiceProvider.php:36-42`) | `ERP_APP_TOKEN_DAYS`, default **90 days** (`config/erp.php:78-80`) |
| Sign-out | Session invalidated | That device's token and its push registration deleted |
| Guard | `auth:sanctum` for both (`routes/api.php:44`) | same |

Both modes hit the same routes, controllers, permission checks and rate limits. There is no
separate "mobile API". **[V]**

### 2.1 How Sanctum decides **[V + I]**

`bootstrap/app.php:24` calls `$middleware->statefulApi()`. Sanctum then treats a request as
session-authenticated only when its `Origin`/`Referer` matches `SANCTUM_STATEFUL_DOMAINS`; any
other request (a native app) is authenticated by bearer token. The repository has **no**
`config/sanctum.php`, so the package defaults apply **[I — vendor code not installed in the
inspected clone]**: tokens are stored SHA-256 hashed, global `expiration` is null, and expiry comes
from the per-token `expires_at` that `createToken()` sets.

A native client must therefore **not** send an `Origin`/`Referer` header matching the web domain,
and must not persist or send cookies (configure Dio without a cookie jar). **[R]**

## 3. Mobile sign-in flow (as implemented)

```
GET  /app/config          public · X-App-Version header → forced-update flag
POST /auth/token          {email, password, device_name}
     201 { token, token_type:"Bearer", expires_at, user, permissions, modules, settings }
GET  /me                  later launches, when a token is stored (401 → sign-in)
GET  /catalog             If-None-Match: <etag> → 304 when unchanged
POST /me/push-devices     {token, platform, app_version?}
```

### 3.1 `POST /auth/token` **[V]** (`AuthController.php:48-66`, `:102-121`)

- Validation: `email` required/email/max 254; `password` required/string/max 200;
  `device_name` required/string/max 100.
- The email is lower-cased; only accounts with `status = 0` (Active) can authenticate.
- Token abilities are `['*']` — there are no scoped abilities.
- `last_login_at` / `last_login_ip` are updated and an audit entry `login` is written with the
  device name.
- Failure is **422** with `errors.email` (never 401): wrong password and suspended account give the
  same message, "These credentials do not match our records."

### 3.2 Throttling **[V]**

| Limit | Scope | Source |
|---|---|---|
| 10 requests/min | `auth/login`, `auth/token`, `auth/forgot-password`, `auth/reset-password` (route group) | `routes/api.php:31-36` |
| 5 failed attempts, 60 s decay | per `lower(email)|ip` — returns 422 on `email` with the seconds to wait | `AuthController.php:104-117` |
| 240 requests/min | every authenticated call, keyed by user id | `AppServiceProvider.php:33` |
| 60/min | `GET /app/config`, `GET /auth/csrf` | `routes/api.php:39-42` |

429 responses carry `Retry-After` and a translated message (`bootstrap/app.php:51-58`).

### 3.3 The sign-in payload **[V]** (`AuthController.php:236-261`)

```jsonc
{
  "user": { "id", "code", "name", "email", "role", "role_label", "locale", "theme",
            "preferences": {…}, "employee": { "id", "code", "name", "department" } | null },
  "permissions": { "<entityType>": { "view": "all"|"own", "create": …, "edit": …,
                                     "delete": …, "approve": …, "export": … } },
  "modules": ["home", "projects", …],   // sidebar sections for this account
  "settings": { …every system setting… }
}
```

`GET /me` returns the same object without the token fields.

### 3.4 Session end and revocation **[V]**

| Event | Effect on tokens | Source |
|---|---|---|
| `POST /auth/logout` with a bearer token | deletes **that** token + its push device; 204 | `AuthController.php:123-136` |
| `PUT /me/password` | deletes every **other** token (+ their push devices); current device stays | `:173-193` |
| `POST /auth/reset-password` (forgot / invitation) | deletes **all** tokens and push devices | `:204-233` |
| `DELETE /me/devices/{id}` | deletes one token (lost phone); 404 for another user's token | `:90-99` |
| Account suspended or soft-deleted | next call → **401** `{"message":"Your account is not active."}` | `EnsureUserIsActive.php` |
| Token older than 90 days | 401 `{"message":"Unauthenticated."}` | Sanctum |

There is **no refresh token**. When any call returns 401 the app deletes the stored token and shows
sign-in. That is the documented contract (`docs/mobile-api.md` §3).

### 3.5 Password reset and invitations **[V]**

- `POST /auth/forgot-password {email}` always answers 200 with the same message (no account
  enumeration). The email links to the **web** page `/reset-password/{token}?email=…`
  (`AppServiceProvider.php:44-54`).
- `POST /auth/reset-password {token, email, password, password_confirmation}` — password rule:
  min 10 characters with letters and numbers (`AuthController.php:209`).
- Accounts that never signed in use the `invites` broker (link valid
  `ERP_INVITE_EXPIRE_MINUTES`, default 10 080 = 7 days); everyone else uses `users` (60 minutes)
  (`config/auth.php:96-111`, `AuthController.php:211-214`).
- New accounts never receive a password; they set it through the invitation link on the web.

**Mobile implication [R]:** v1 keeps password setting on the web, exactly as `docs/mobile-api.md`
prescribes. Handling the reset link inside the app would need verified app links for
`/reset-password/*` — a later, optional enhancement (see `MOBILE_API_REQUIREMENTS.md`).

### 3.6 Preferences **[V]** (`AuthController.php:151-171`)

`PATCH /me/preferences` accepts `locale` (`ar|en`), `theme` (`light|dark|system`) and
`preferences.{homeCollection (projects|tasks|approvals), sidebarCollapsed, reducedMotion,
notificationBadge, emailAlerts, emailDigest}`. The app should write locale and theme here so web
and mobile stay in step, and send `X-Locale` on every call (`SetLocale.php:14` — header wins over
the stored preference; default `ar`).

## 4. Authorisation is entirely server-side **[V]**

Every record call re-checks the role × module × action matrix, record scoping, four-eyes approval
and approval freeze on the server (`app/Erp/Permissions.php`, `app/Erp/RecordService.php`).
The client receives three read-only hints and must treat them as **UI hints only**:

1. `permissions[type][action] = "all" | "own"` (sign-in payload and `GET /catalog`).
2. `modules` (which sections to show).
3. Per record, `abilities { edit, delete, approve, transitions[], comment }`
   (`RecordService.php:592-598`).

Details: `PERMISSIONS_AND_BUSINESS_RULES.md`.

## 5. Private attachments **[V]**

- Upload: `POST /api/v1/attachments` (multipart, field `file`), 30/min.
- Download: `GET /api/v1/attachments/{id}` **or** the canonical link `GET /attachments/{id}`
  (`routes/web.php:19-22`, `auth:sanctum`, 120/min). Attachment objects carry
  `url = https://<host>/attachments/{id}` (`app/Models/Attachment.php`).
- Both accept the bearer token; access requires read access to the owning record.
- There are no signed/temporary URLs, so **every image and file request needs the
  `Authorization` header** — image widgets must be given headers, and links cannot be handed to
  an external viewer or browser.

Contract details are in `API_REFERENCE.md` §Attachments.

## 6. Transport and platform hardening observed on the live site **[V]**

Response headers on `erpnew.findosystem.com` (2026-12-01): HSTS
(`max-age=31536000; includeSubDomains`), `X-Frame-Options: DENY`, `nosniff`,
`Referrer-Policy: strict-origin-when-cross-origin`, strict CSP with per-request nonce on HTML,
`Permissions-Policy: camera=(), microphone=(self), geolocation=(), payment=()`
(`app/Http/Middleware/SecurityHeaders.php:21-46`). Session cookie: `Secure; HttpOnly;
SameSite=Lax`.

Two observations that matter to the mobile project:

- **`geolocation=()` disables the browser Geolocation API for the web app.** GPS check-in
  (`lat`/`lng` on `POST /attendance/punch`) can therefore only be satisfied by a native client,
  or by being on the office network. **[V header, I consequence]** — confirm with the team
  (`OPEN_QUESTIONS.md`).
- API responses carry `Access-Control-Allow-Origin: *` (Laravel's default CORS config; the repo has
  no `config/cors.php`). Irrelevant to a native client, noted for completeness.

## 7. Security observations for the backend owner

These are findings, not changes. Nothing was modified.

| # | Observation | Evidence | Risk | Suggested action |
|---|---|---|---|---|
| S1 | The sign-in payload and `GET /me` return **all** system settings to **every** account, including `office_location`, `attendance_networks`, penalty/reward amounts and `ads_lead_owner`. `GET /admin/settings` likewise has no permission check beyond sign-in (only its `editable` flag is permission-based). | `AuthController.php:259` → `Setting::values()` (`Setting.php:11-43`); `SystemController.php:60-63` | Low–medium (internal data exposure to all staff; office IP ranges) | Return a whitelisted subset to non-admins. **[R]** |
| S2 | Forced update is advisory: `update_required` is computed, but no endpoint rejects an outdated app. | `AppController.php:27-54` | Low | Optional `X-App-Version` middleware returning 426. **[R]** |
| S3 | Tokens have a single `*` ability and no device binding. | `AuthController.php:56` | Low (standard for first-party apps) | Accept for v1. |
| S4 | No refresh/rotation: a stolen token is valid until expiry, sign-out, password change or device revocation. | §3.4 | Medium on rooted/jailbroken devices | Secure storage + optional biometric gate in the app. **[R]** |
| S5 | `Idempotency-Key` protects only attendance punches and inbox message sends. Other POSTs are not idempotent. | `AttendanceController.php:128-136`, `InboxController.php:81-93` | Medium for retried creates on flaky networks | App must not auto-retry non-idempotent POSTs. **[R]** |
| S6 | Push is currently **off** on the live server (`push_enabled: false`). | live `GET /app/config` | Functional | Server needs the Firebase service-account file. |
| S7 | Live `attachment_max_kb` is **204 800** (200 MB), not the documented 10 MB default; uploads are single-request multipart. | live `GET /app/config`; `Setting.php:34` | Reliability on mobile networks | Client-side size guard + progress/cancel. **[R]** |

## 8. Recommended mobile strategy **[R]**

1. **Use the existing bearer-token flow unchanged.** No backend change is required to sign in.
2. **Storage:** token in `flutter_secure_storage` (Android Keystore-backed
   EncryptedSharedPreferences, iOS Keychain with `first_unlock_this_device`). Never in
   `SharedPreferences`, logs, crash reports or analytics.
3. **Device name:** send a human-readable model name (e.g. "Samsung S24") — it is what the user
   sees in the devices list.
4. **Dio interceptors:** (a) add `Authorization`, `Accept: application/json`, `X-Locale`;
   (b) on 401 → clear token, drop caches, route to sign-in, exactly once (guard against a
   stampede of parallel 401s); (c) on 429 → honour `Retry-After`; (d) on 503 → "updating" state.
5. **No cookies, no CSRF** in the mobile client.
6. **Session-bound caches:** everything cached on device (catalog, lists, drafts) is keyed by user
   id and wiped on sign-out/401, because record visibility is per account.
7. **Optional app lock:** biometric/PIN gate on resume using `local_auth`. This is a local
   convenience lock; it does not replace the token. Decision needed (`OPEN_QUESTIONS.md`).
8. **Sensitive screens** (payslips): exclude from screenshots/app-switcher previews
   (`FLAG_SECURE` / iOS privacy overlay) — decision needed.
9. **Certificate pinning:** not recommended for v1 (operational risk on certificate renewal);
   revisit if the threat model requires it.
10. **Logout:** call `DELETE /me/push-devices` is unnecessary — `POST /auth/logout` already removes
    the device's push registration (`AuthController.php:130-135`).

## 9. Unresolved

- Whether S1 is intentional (the web client reads several settings client-side).
- Whether `SANCTUM_STATEFUL_DOMAINS`, `SESSION_DOMAIN` and trusted proxies are set as the README
  prescribes on production — not visible from outside.
- Whether a staging environment and test accounts exist for integration testing. No credentials
  were provided for this phase, so nothing behind sign-in was exercised on the live site.
