# Permissions and Business Rules

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository.
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.

**How this was produced.** Sections 1–5 and 9 come from a full reading of `app/Erp/Permissions.php`,
`app/Erp/RecordService.php`, `app/Erp/Approvals.php`, `app/Erp/RecordValidator.php`,
`app/Erp/Catalog.php`, `app/Erp/Notifier.php`, the record / workspace / system / auth / app
controllers and a scripted dump of `resources/erp/catalog.json`. Sections 6–8 are based on the
hook-level extraction made earlier in this phase and were spot-checked against the source
(`routes/console.php`, `Notifier.php`, the stale stage-index sites, `record-sheet.tsx`).

**The test suite was NOT executed in this phase** (dependencies were not installed, nothing was
migrated or run). Wherever this document says "pinned by test" it means *the test source asserts
it*, not *the suite currently passes*.

**Conventions used by the server everywhere [V]**

| Convention | Detail | Source |
|---|---|---|
| Business-rule failure | `ValidationException::withMessages([field => message])` → HTTP **422**, body `{message, errors: {field: [msg]}}` | `app/Erp/Hooks/EntityHooks.php:51-54` |
| Permission / missing / conflict | Symfony `AccessDeniedHttpException` (**403**), `NotFoundHttpException` (**404**), `ConflictHttpException` (**409**); body `{message}` **[I]** (Laravel's default JSON renderer — `bootstrap/app.php:33-58` adds no custom shape for them) | `app/Erp/RecordService.php:17-19` |
| "Message key" | The English sentence itself is the translation key (`lang/ar.json`). The text returned is translated by the `X-Locale` header, else the account's locale, else `ar` | `app/Http/Middleware/SetLocale.php:12-18` |
| What a client may key on | **status code + field key** only. Never match on message text (it is localized) | — **[R]** |
| Status values | A record's `status` is an index into the stage list named by the entity's `status` key in the catalog | `app/Erp/Catalog.php:102-105` |

Stage indexes referred to below **[V]** (catalog dump):

| Stage key | Indexes |
|---|---|
| `approval` | 0 Draft · 1 Pending approval · 2 Approved · 3 Rejected |
| `tasks` | 0 Not started · 1 In progress · 2 Completed |
| `creative` (design + video requests) | 0 Not started · 1 In progress · 2 In review · 3 Completed |
| `deals` (also leads, renewals) | 0 New · 1 Qualified · 2 Meeting · 3 Proposal · 4 Negotiation · 5 Won · 6 Lost |
| `tickets` (also incidents, escalations, conversations) | 0 Open · 1 Assigned · 2 In progress · 3 Waiting for client · 4 Resolved · 5 Closed |
| `changes` | 0 Requested · 1 Impact analysis · 2 Quoted · 3 Approved · 4 In progress · 5 Delivered · 6 Closed |
| `invoice` | 0 Draft · 1 Issued · 2 Partially paid · 3 Paid |
| `active` (payments, users, employees, …) | 0 Active · 1 Pending · 2 Completed · 3 Archived |
| `release` (runs, qa, builds, releases) | 0 Scheduled · 1 Running · 2 Succeeded · 3 Failed |
| `attendance` | 0 Present · 1 Late · 2 On leave |
| `notification` | 0 Unread · 1 Read |
| `leaveType` | 0 Annual · 1 Casual · 2 Sick · 3 Unpaid · 4 Other |
| `priority` | 0 Low · 1 Normal · 2 High · 3 Critical |

---

## 1. Access-control model

Three layers decide every request. They are evaluated in this order by
`Permissions::access()` and `Permissions::scope()`.

### 1.1 Layer A — role × module × action matrix **[V]**

| Aspect | Behaviour | Source |
|---|---|---|
| Actions | exactly 6: `view`, `create`, `edit`, `delete`, `approve`, `export` | `app/Erp/Permissions.php:17` |
| Granularity | per **module** (13 modules), not per entity. An entity inherits the grants of its `module` | `app/Erp/Permissions.php:136` |
| Storage | table `role_permissions(role, module, action)`; a row = granted, no row = denied | `app/Erp/Permissions.php:88-98`, `:292-299` |
| Cache | `Cache::rememberForever('erp.permissions')`, flushed on every change | `app/Erp/Permissions.php:90`, `:100-103` |
| Defaults | `Permissions::defaults()` seeded by `seedDefaults()` (`insertOrIgnore`, so hand-made grants survive) | `app/Erp/Permissions.php:30-72`, `:301-313` |
| Super Admin | bypasses the matrix: `canModule()` returns true, `matrix('super')` is all true, and the role cannot be edited | `app/Erp/Permissions.php:107-109`, `:268`; `app/Http/Controllers/Api/SystemController.php:49` |
| Who edits it | Super Admin only: `PUT /admin/permissions {role, module, action, allowed}`; else **403** "Only a Super Admin can change permissions."; audited as `permission` | `app/Http/Controllers/Api/SystemController.php:44-58` |
| Who reads it | `GET /admin/permissions?role=` needs Super Admin or `admin`/`view` (default: CEO); unknown role → 404; default role `developer` | `app/Http/Controllers/Api/SystemController.php:30-42`, `:353-356` |

### 1.2 Layer B — access mode per entity and action **[V]**

`Permissions::access(user, action, type)` returns `'all'`, `'own'` or `null` (= none). First match wins
(`app/Erp/Permissions.php:119-144`):

| # | Condition | Result | Note |
|---|---|---|---|
| 1 | `type === 'notifications'` | `own` for `view` and `edit`, `null` for everything else | applies to **every** role, Super Admin included (checked before the super bypass) |
| 2 | entity is `readonly` (only `audit`) and action is not `view`/`export` | `null` | also before the super bypass: nobody can write audit rows |
| 3 | user is Super Admin | `all` | |
| 4 | entity has `restricted` roles (only `payroll`: `["super","ceo"]`) and the user's role is not in it | `own` for `view` on payroll, `null` for every other action | "Employees may still read their own payslips" |
| 5 | the role has the action on the entity's module | `all` | Layer A |
| 6 | entity is `selfService` (`timesheets`, `expenses`, `leave`) and action ∈ `view, create, edit, delete` | `own` | never `approve` or `export` |
| 7 | otherwise | `null` | |

`Permissions::can()` is `access() !== null` (`:146-149`). The client receives the result of this function
for every entity and action as `permissions: {type: {action: "all" | "own"}}` (a missing action = denied)
in the sign-in payload, `GET /me` and `GET /catalog` (`app/Erp/Permissions.php:276-290`;
`app/Http/Controllers/Api/AuthController.php:253`; `app/Http/Controllers/Api/AppController.php:65`, `:77`). **[V]**

### 1.3 Layer C — row scoping **[V]**

`Permissions::scope()` is applied to every list, detail lookup, picker, search, bookmark, export and
approvals query through `RecordQuery::base()` (`app/Erp/RecordQuery.php:12-18`;
`app/Erp/Permissions.php:152-171`).

| View mode | Rows returned | Source |
|---|---|---|
| `null` | none (`WHERE 1 = 0`) | `:155-157` |
| notifications | `user_id = me` OR (`owner_id = my employee`, when the account is linked to an employee) | `:158-162` |
| `own` | `created_by = me` OR `employee_id = my employee` (if the entity has an `employee` field) OR `owner_id = my employee` (if it has an `owner` field). Not affected by `record_scoping` | `:174-186` |
| `all`, Super Admin | every row | `:166` |
| `all`, setting `record_scoping` = false | every row | `:166` |
| `all`, `record_scoping` = true (default) | every row, **narrowed** as below | `:166-168`, `:233-259` |

Narrowing rules (`narrow()`):

| Rule | Applies to | Rows kept |
|---|---|---|
| Personal calendar | **every non-super role**, entity `calendar` | `created_by = me` OR `owner_id = my employee` (`:238-247`) |
| `OWN_ROWS` (`:78-85`) | `developer`, `qa`: `tasks` (owner, reporter), `timesheets` (employee), `files` (owner), `folders` (owner) | `created_by = me` OR any listed field = my employee |
| | `sales`: `leads`, `deals`, `activities`, `files`, `folders` (all by owner) | same |
| | `designer`, `motion`: `creative`, `videos`, `files`, `folders` (all by owner) — both roles get both request types | same |
| Account without a linked employee | any narrowed entity | only `created_by = me` ("never NULL owners", `:251-256`) |
| Project managers | no entry in `OWN_ROWS` → **see every project and task** (`:228-232`; pinned by `tests/Feature/TeamWorkflowTest.php:104-120`) | all |

Related helpers:

| Helper | Meaning | Source |
|---|---|---|
| `isOwn(user, type, record)` | `created_by = me`, or `employee_id` / `owner_id` = my employee (notifications: `user_id = me` or `owner_id = my employee`) | `app/Erp/Permissions.php:197-215` |
| `isDoer(user, type, record)` | the entity has an `owner` field and `owner_id` = my employee | `app/Erp/Permissions.php:192-195` |
| `filesForSelf(user, type)` | `timesheets` + role `developer`/`qa` + not super + `record_scoping` on → the `employee` field is forced to the actor even though their mode is `all` | `app/Erp/Permissions.php:221-225` |

A row outside the user's scope is **404** "Record not found.", not 403; no view access at all is **403**
"You do not have access to these records." (`app/Erp/RecordService.php:25-33`). **[V]**

### 1.4 Sidebar (`nav`) is presentation, not security **[V]**

`Catalog::inNav(role, module)` is true when the role has no `nav` list or the module is in it
(`app/Erp/Catalog.php:145-150`). It filters only (a) the `modules` array of the sign-in payload / `GET /me`
(`AuthController.php:255-258`), (b) the `modules` array of `GET /catalog` (`AppController.php:71-75`) and
(c) the deep-link path in emails (`Catalog.php:166-167`). It is **not** consulted by `Permissions::access`.
`home` is always included. Consequence: an Account Manager has `clients` `view/create/edit` but `clients`
is not in her `modules`; the `entities` and `permissions` of `GET /catalog` still contain the clients-module
entities because that list is filtered by view permission, not by `nav` (`AppController.php:65`, `:76`).
**[R]** Build mobile navigation from `modules`, but resolve pickers, deep links and related records from
`permissions`.

---

## 2. Roles and the default permission matrix

### 2.1 The 11 roles **[V]** (`resources/erp/catalog.json` → `roles`)

| Key | English | Arabic | `nav` restriction |
|---|---|---|---|
| `super` | Super Admin | مدير النظام | — (all) |
| `ceo` | CEO | المدير التنفيذي | — |
| `pm` | Software Project Manager | مدير المشاريع البرمجية | — |
| `developer` | Developer | مطوّر | — |
| `qa` | QA Tester | مختبر جودة (تيستر) | — |
| `sales_manager` | Sales Manager | مدير المبيعات | — |
| `sales` | Sales Executive | مسؤول مبيعات | — |
| `account` | Account Manager (Social Media) | أكاونت مانجر (سوشيال ميديا) | `home`, `am`, `marketing` |
| `designer` | Graphic Designer | جرافيك ديزاينر | `home`, `am` |
| `motion` | Motion Designer | موشن جرافيك | `home`, `am` |
| `media_buyer` | Media Buyer | ميديا باير | `home`, `am`, `marketing` |

`users.role` defaults to `developer`. Roles `cto, manager, finance, hr, support` were removed by migration
`database/migrations/2026_11_15_000100_company_roles.php:18` (from the notes; not re-read). **[V]**

### 2.2 The 13 modules **[V]**

`home` Workspace · `sales` Sales & CRM · `clients` Clients & contracts · `projects` Projects & delivery ·
`engineering` Engineering & IT · `support` Service desk · `am` Client accounts · `marketing` Marketing ·
`finance` Finance & accounting · `hr` HR & people · `comms` Communications · `ai` AI operations ·
`admin` Admin & settings.

### 2.3 DEFAULT matrix **[V]** (`app/Erp/Permissions.php:30-72`)

Cell letters: **V** view · **C** create · **E** edit · **D** delete · **A** approve · **X** export · `—` nothing.
Constants: `ALL` = VCEDAX, `WORK` = VCE, `DESK` = VCED (`:19-23`).

| Role | home | sales | clients | projects | engineering | support | am | marketing | finance | hr | comms | ai | admin |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `super` | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass | bypass |
| `ceo` | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX | VCEDAX |
| `pm` | VCED | — | VCE | VCEDAX | VCEDAX | VCEX | — | — | — | — | VCE | V | — |
| `developer` | VCED | — | — | VCE | VCE | VE | — | — | — | — | — | — | — |
| `qa` | VCED | — | — | VE | VCE | VCE | — | — | — | — | — | — | — |
| `sales_manager` | VCED | VCEDAX | VCEAX | V | — | — | — | V | V | — | VCEDAX | — | — |
| `sales` | VCED | VCE | VCE | — | — | — | — | — | — | — | VCE | — | — |
| `account` | VCED | — | VCE | — | — | — | VCEDAX | VCEDAX | — | — | — | — | — |
| `designer` | VCED | — | — | — | — | — | VCE | — | — | — | — | — | — |
| `motion` | VCED | — | — | — | — | — | VCE | — | — | — | — | — | — |
| `media_buyer` | VCED | — | V | — | — | — | VX | VCEX | — | — | — | — | — |

Observations **[V]**:

- Only `super` and `ceo` have anything on `hr` and `admin`; only `ceo` (and read-only `sales_manager`) on `finance`.
- `super` has no rows in `role_permissions`; the table above shows its effective access.
- **The live matrix may differ**: it is editable at run time (§1.1) and several migrations moved grants
  (`2026_11_22_000100_…`, `2026_11_23_000100_…`, `2026_11_26_000100_…` per the notes). The app must use the
  `permissions` object from the server, never this table. **[R]**

---

## 3. What each role sees on mobile-relevant entities

Derived from §1 with the **default** matrix and `record_scoping` = true. "all" = every row; "mine" = rows
narrowed by `OWN_ROWS`; "own" = self-service / restricted `own` mode; "none" = 403 on the records API.
With `record_scoping` = false every "mine" and "personal" becomes "all"; "own" is unchanged. **[V]** for the
mechanism, **[I]** for each cell (computed, not individually pinned by a test).

| Entity (module) | super | ceo | pm | developer | qa | sales_manager | sales | account | designer | motion | media_buyer |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `tasks` (projects) | all | all | all | mine: owner / reporter / created | mine: owner / reporter / created | all (read only) | none | none | none | none | none |
| `timesheets` (projects, selfService) | all | all | all | mine: employee / created | mine: employee / created | **all** to view; own to create / edit / delete | own | own | own | own | own |
| `leads` (sales) | all | all | none | none | none | all | mine: owner / created | none | none | none | none |
| `deals` (sales) | all | all | none | none | none | all | mine: owner / created | none | none | none | none |
| `activities` (sales) | all | all | none | none | none | all | mine: owner / created | none | none | none | none |
| `creative` (am) | all | all | none | none | none | none | none | all | mine: owner / created | mine: owner / created | all (view + export only) |
| `videos` (am) | all | all | none | none | none | none | none | all | mine: owner / created | mine: owner / created | all (view + export only) |
| `files` (home) | all | all | all | mine: owner / created | mine: owner / created | all | mine: owner / created | all | mine: owner / created | mine: owner / created | all |
| `folders` (home) | all | all | all | mine: owner / created | mine: owner / created | all | mine: owner / created | all | mine: owner / created | mine: owner / created | all |
| `calendar` (home) | all | personal | personal | personal | personal | personal | personal | personal | personal | personal | personal |
| `leave` (hr, selfService) | all | all | own | own | own | own | own | own | own | own | own |
| `expenses` (finance, selfService) | all | all | own | own | own | **all** to view; own to create / edit / delete | own | own | own | own | own |
| `payroll` (hr, restricted) | all | all | own, view only | own, view only | own, view only | own, view only | own, view only | own, view only | own, view only | own, view only | own, view only |
| `attendance` (hr) | all | all | none¹ | none¹ | none¹ | none¹ | none¹ | none¹ | none¹ | none¹ | none¹ |
| `notifications` (home) | own | own | own | own | own | own | own | own | own | own | own |

¹ `attendance` is not self-service, so `GET /records/attendance` is 403 for everyone without `hr`/`view`.
A person still reaches **their own** attendance through dedicated endpoints: `GET /attendance/today`,
`POST /attendance/punch`, `GET /attendance/points/{own employee id}` and
`GET /calendar?employee={own employee id}&from=&to=` (`app/Http/Controllers/Api/WorkspaceController.php:125-135`).
`GET /attendance/board` and `GET /attendance/points` need attendance view = `all`. **[V]**

Why, per row:

| Entity | Reason |
|---|---|
| `tasks` | no `selfService`; visible only with `projects`/`view`; `developer`/`qa` are in `OWN_ROWS`; PM is not (§1.3). QA has `projects` V+E only → cannot **create** tasks (403); developers can |
| `timesheets` | `selfService` → `own` for anyone without the module grant; `sales_manager` has `projects`/`view` so the *view* mode is `all` and is not narrowed (no `OWN_ROWS` entry) while create/edit/delete fall back to `own` |
| `leads`, `deals`, `activities` | module `sales`; `sales` is narrowed by owner |
| `creative`, `videos` | module `am`; designers and motion designers are narrowed to requests assigned to (or created by) them; `media_buyer` has `am` V+X and no narrowing |
| `files`, `folders` | module `home` (every role has `DESK`); only the five narrow roles are limited to their own |
| `calendar` | personal for every non-super role (pinned by `tests/Feature/PrivacyAndPickersTest.php:13-33`: someone else's event is 404) |
| `leave` | `hr` belongs to CEO only by default; everyone else files for themselves |
| `expenses` | as `leave`; note that `expenses` has **no `employee` or `owner` field**, so "own" means `created_by = me` only, and the forced-employee rule (§4.2) does not apply to it |
| `payroll` | rule 4 of §1.2; own = `employee_id = my employee` |
| `notifications` | rule 1 of §1.2 |

Side effects of these modes that matter to a client **[V]**:

- Pickers: `GET /records/{type}/options` is allowed when the user can view the type **or** can create/edit any
  entity that references it; in the second case the picker query is **not scoped**
  (`app/Http/Controllers/Api/RecordController.php:146-191`). `payroll` is always 403 (`:149`).
- `related` in a record's detail lists only types the user may view, each through its own scope
  (`app/Erp/RecordService.php:531-550`).
- Filters `mine=1` (owner, else employee, else creator) and `filter[field]=me` exist on lists
  (`app/Erp/RecordQuery.php:21-50`); they narrow further, they never widen.

---

## 4. Record lifecycle rules (`app/Erp/RecordService.php`)

Endpoints (`routes/api.php:135-146`): `GET|POST /records/{type}`, `GET|PATCH|DELETE /records/{type}/{id}`,
`POST …/{id}/transition`, `POST …/{id}/decision`, `POST …/{id}/comments`. Every endpoint that takes an `{id}`
first calls `find()` → 403 / 404 as in §1.3. **[V]**

### 4.1 Create / update — order of checks **[V]**

A request stops at the **first** failure in this order (`RecordService.php:47-124`):

| # | Check | HTTP | Field key | English message | Source |
|---|---|---|---|---|---|
| 1 | access mode for `create` / `edit` is `null`, or it is `own` and the record is not the user's (`isOwn`) | 403 | — | "You do not have permission to change this record." | `:49-52` |
| 2 | `notifications`: every input key except `status` and `lock_version` is silently dropped | — | — | — (200; pinned by `tests/Feature/ApprovalIntegrityTest.php:119-135`) | `:53-56` |
| 3 | self-service: no employee linked to the account | 422 | `employee` | "Link your account to an employee profile first." | `:57-62` |
| 4 | field validation (`RecordValidator`, §4.3) | 422 | each field | Laravel validation messages | `:64` |
| 5 | `conversations` connected to a provider: `channel` changed | 422 | `channel` | "The channel of a connected conversation cannot be changed." | `:65-68` |
| 6 | status guards (§4.4) | 422 | `status` | see §4.4 | `:70`, `:167-189` |
| 7 | frozen record (§4.5), updates only | 422 | `status` or first changed field | see §4.5 | `:71-73`, `:238-255` |
| 8 | attachment guard (§4.6) | 422 | the file field | "Upload the attachment again." | `:74`, `:302-318` |
| 9 | entity hook `validate()` (§6) | 422 | per rule | per rule | `:75-76` |
| 10 | **inside the DB transaction**: optimistic lock (§4.7) | 409 | — | "Someone else changed this record. Reload it and try again." | `:80-85` |
| 11 | hook `saving()` (may still 422, e.g. invoice/payment re-check under row lock) | 422 | per rule | per rule | `:90` |
| 12 | write: on create `code = Sequence::next`, `created_by`, `status ??= 0`; on update `lock_version + 1`; always `updated_by` | — | — | — | `:91-100` |
| 13 | document lines rewritten, attachments linked / removed, hook `saved()`, Drive sync jobs, audit `create` / `update` with diff, "approval needed" notification if the record just entered its pending stage | — | — | — | `:102-118` |

Responses: create → **201**, update → **200**, both `{data, refs, related, comments, activity, warnings,
abilities, meta}` (`RecordController.php:52-75`). `meta` comes from the hook (`pullMeta`) and is used for
invitation links (§6.11).

### 4.2 Forced `employee` for self-service **[V]**

When the access mode is `own` **or** `filesForSelf()` is true, and the entity has an `employee` field, the
server overwrites `input.employee` with the actor's employee id, whatever was sent
(`RecordService.php:57-62`; pinned by `tests/Feature/ApprovalIntegrityTest.php:108-117`,
`tests/Feature/PermissionsTest.php:46-51`).

| Entity | Has `employee` field | Effect |
|---|---|---|
| `leave` | yes | forced for every own-mode user |
| `timesheets` | yes | forced for own-mode users **and** for `developer` / `qa` (who are in `all` mode) while `record_scoping` is on |
| `expenses` | **no** | nothing to force; ownership is `created_by` only |

### 4.3 Field validation (`app/Erp/RecordValidator.php`) **[V]**

| Rule | Detail | Source |
|---|---|---|
| `name` | required on create, optional on update; string ≤ 160 | `:69` |
| `status` | optional integer `0 … stages − 1` of the entity's stage list | `:70` |
| `lock_version` | **prohibited** on create; **required** integer ≥ 1 on update | `:71` |
| catalog `required` fields | `required` on create; `sometimes\|required` on update (may be omitted, may not be emptied) | `:76-78` |
| other fields | `sometimes\|nullable` | `:78` |
| Types | `ref`: 26-char id existing and not soft-deleted · `enum`: integer within its stage list · `role`: a role key · `textarea` ≤ 5000 · `email` RFC ≤ 254 · `phone` ≤ 40, `^[0-9+()\-\s]{4,40}$` · `url` http/https ≤ 1000 · `number` 0 … 999 999 999 · `money` 0 … 9 999 999 999.99 · `percent` 0 … 100 · `rating` 1 … 5 · `date` `Y-m-d` · `time` `H:i` · `datetime` any date · `boolean` · `file` 26-char attachment id · anything else string ≤ 300 | `:103-125` |
| `items` | array of 1 … 200 lines; `name` ≤ 160, `qty` integer 1 … 1 000 000, `price` 0.01 … 9 999 999 999; errors keyed `items.{i}.{name\|qty\|price}` | `:80-86` |
| `files` | array ≤ 20 distinct 26-char attachment ids | `:89-94` |
| Date order | when the entity has `date` and `end` / `due`: value earlier than `date` → 422 on `end` / `due`: "The :attribute must be on or after the start date." (compared on the record as it will be saved) | `:29-42` |
| Totals | Σ `round(qty × price, 2)` > `999999999999.99` → 422 on the items field: "The total amount is too large." | `:14`, `:43-56` |

Array-valued scalar query parameters (`status[]=`, `sort[]=`, `q[]=`) are refused with 422 by the
`ScalarQuery` middleware; `filter[field]=` is the supported array form (pinned by
`tests/Feature/ApprovalIntegrityTest.php:146-153`). **[V]**

### 4.4 Status guards (`guardStatus`, `RecordService.php:167-189`) **[V]**

All four fail with **422** on field `status`, checked in this order:

| # | When | Message |
|---|---|---|
| 1 | update, edit mode is `own`, the entity has an approval, and the stored status is neither `0` nor the pending index | "This request was already decided and can no longer be edited." |
| 2 | create, the entity has `transitions`, and `status ≠ 0` | "New records start at the first stage." |
| 3 | update that changes `status`, the entity has `transitions`, and the target is not in `transitions[current]` | "This stage transition is not allowed." |
| 4 | the move is a **decision** (§4.10) and the user is not Super Admin | "Use Approve or Reject to decide this request." |

- The Super Admin exception covers **only rule 4** ("may still set them directly (e.g. imports)", `:184-188`).
  Rules 2 and 3 bind Super Admin too; rule 1 can never apply to them (their mode is `all`).
- Entities **without** `transitions` accept any other status change by an ordinary `PATCH` (e.g. Draft ↔ Pending on
  `approval`-staged entities, Draft ↔ Issued on invoices, any ticket-like stage on incidents / escalations).
- Rule 1 means an own-mode requester may edit while Draft or Pending (including moving Draft → Pending to submit and
  back), but a **rejected** request can never be edited again — a new request must be filed. **[V code / I workflow]**

### 4.5 Frozen records (`lockOnApproval`) **[V]**

A record is *frozen* when its entity has `lockOnApproval` and its status equals the approve index
(`RecordService.php:227-232`). Seven entities: `timesheets`, `expenses`, `budgets`, `ledger`, `leave`, `payroll`,
`budgetChanges`. Super Admin is exempt from everything below (`:240`).

| Request on a frozen record | Result | Source |
|---|---|---|
| status stays Approved and any field differs from the stored value | 422 on the **first changed field key**: "Approved records are locked. An approver must return it to pending approval first." | `:252-254` |
| status stays Approved and nothing differs (form re-sent unchanged) | accepted (still bumps `lock_version` and writes an `update` audit entry) | `:252`, `:93`, `:110-117` |
| status → Pending by a user whose `approve` access is `all` | accepted; the guard returns before comparing fields, so other fields sent in the same request are saved too | `:245-250` |
| status → anything else, or → Pending by a non-approver | 422 on `status`: "Only an approver can reopen an approved record, and only back to pending approval." | `:246-248` |
| status → Rejected (non-super) | stopped earlier by status guard 4 | `:186-188` |
| own-mode requester, any edit | stopped earlier by status guard 1 | `:175-177` |
| delete (non-super, **approvers included**) | 409 — see §4.8 | `:397-399` |

"Changed" compares with tolerance: empty = null; numbers / money / percent / rating / enum at 2 decimals; booleans
as booleans; strings trimmed; `files` as sorted id lists; `status`, `lock_version` and `items` fields are ignored
(`changedKeys`, `:258-300`). Reopening is **not** subject to the four-eyes rule (only `approve` access is checked),
so an approver can return their own approved record to Pending — they still cannot approve it again (§4.10).
After a reopen the record needs a fresh decision and approvers are notified again (`:375-382`).

### 4.6 Attachment guard **[V]**

For every `file` / `files` field present and non-empty in the request, each id must be either already linked to
**this** record or an **unlinked upload made by the same user**; otherwise 422 on that field: "Upload the
attachment again." (`RecordService.php:302-318`). On save the list sent is the **full** list: attachments of that
field left out are deleted from disk (or trashed on Google Drive) and unlinked (`:345-373`). Upload flow and limits
are in §6.12.

### 4.7 Optimistic locking **[V]**

- Every `PATCH` must carry the `lock_version` the client last read (required integer ≥ 1, §4.3).
- Inside the transaction the row is locked (`SELECT … FOR UPDATE`) and compared; a mismatch → **409**
  "Someone else changed this record. Reload it and try again." (`RecordService.php:80-85`).
- `lock_version` is incremented by updates (`:93`), transitions (`:453`), decisions (`:485`), "mark all read"
  (`RecordController.php:250`) and server-side side effects (invoice balance sync, leave balance on the employee —
  §6). A client must replace its copy with the response after **every** mutation. **[V]**
- `transition` and `decision` do **not** take a `lock_version`; they re-read the status under a row lock instead
  (§4.9, §4.10).

### 4.8 Delete (`RecordService.php:384-424`) **[V]**

Checked in this order; success is **204** with no body (`RecordController.php:105-111`):

| # | Check | HTTP | Message |
|---|---|---|---|
| 1 | delete mode is `null`, or `own` and not the user's record | 403 | "You do not have permission to delete this record." |
| 2 | entity `users` and the record is the actor's own account | 409 | "You cannot delete your own account." |
| 3 | mode `own`, the entity has an approval, status is neither 0 nor pending | 409 | "This request was already decided and can no longer be edited." |
| 4 | not Super Admin and the record is frozen (§4.5) | 409 | "Approved records cannot be deleted. An approver must return it to pending approval first." |
| 5 | a non-deleted row of another entity references it through a `ref` field (notifications never count) | 409 | "This record is referenced by other records. Remove the references first." followed by ` (label، label)` — the blocking entity labels in the request language, joined with the Arabic comma |
| 6 | soft delete, hook `deleted()`, audit `delete` — one transaction | — | — |

Deletes are soft (`deleted_at`); there is no restore endpoint for records (§6.12).

### 4.9 Transition — `POST /records/{type}/{id}/transition {status}` (`RecordService.php:426-461`) **[V]**

| # | Check | HTTP | Field | Message |
|---|---|---|---|---|
| 0 | body: `status` required integer ≥ 0 (`RecordController.php:115`) | 422 | `status` | Laravel validation |
| 1 | `edit` access is not `all` — **own-mode users can never transition** | 403 | — | "You do not have permission to change this record." |
| 2 | the entity has no `transitions` | 404 | — | "This record type has no workflow stages." |
| 3 | target not in `transitions[current]` | 422 | `status` | "This stage transition is not allowed." |
| 4 | the move is a decision (§4.10) → handed to `decide()` with no note; all decision rules and errors apply | — | — | — |
| 5 | inside the transaction: stored status no longer equals the status the request started from | 409 | — | "Someone else changed this record. Reload it and try again." |
| 6 | write status, `updated_by`, `lock_version + 1`; hook `transitioned()`; audit `transition` with `{status: {from, to}}`; "approval needed" notification if it entered the pending stage | — | — | — |

Entities with `transitions` (7) **[V]** (catalog dump):

| Entity | Allowed moves |
|---|---|
| `tasks` | 0→1,2 · 1→0,2 · 2→0,1 |
| `leads` | any stage → any other stage |
| `deals` | 0→1,6 · 1→0,2,6 · 2→1,3,6 · 3→2,4,6 · 4→3,5,6 · 5→(none, terminal) · 6→0 |
| `tickets` | 0→1 · 1→0,2 · 2→1,3,4 · 3→2,4 · 4→2,5 · 5→0 |
| `changes` | 0→1 · 1→0,2 · 2→1,3 · 3→2,4 · 4→3,5 · 5→4,6 · 6→(none) |
| `creative`, `videos` | 0→1,2 · 1→0,2 · 2→1 · 3→1 |

The same table also constrains ordinary `PATCH`es of `status` (status guard 3). Response = the detail payload.

### 4.10 Decisions — `isDecision`, `mayDecide`, `decide` **[V]**

**`isDecision(type, from, to)`** (`RecordService.php:196-204`):

1. false if the entity has no `approval`, if `from === to`, or if `to` is neither the approve nor the reject index;
2. entity **without** `transitions`: **true** — any move *into* the approve or reject index, from any status (or on
   create), is a decision;
3. entity **with** `transitions` (`changes`, `creative`, `videos`): true **only when `from` is the pending index**.
   On these staged workflows the reject index is also an ordinary step, so e.g. `changes` 0→1 and `creative` 0→1
   or 3→1 are plain transitions.

**`mayDecide(type, record, user)`** (`:207-224`) — "may this user approve or reject this record, ignoring its stage":

| Condition | Result |
|---|---|
| `approve` access is not `all` | no |
| Super Admin | yes (the only exemption from four-eyes) |
| entity is `requesterApproves` (`creative`, `videos`) | yes unless the user is the **doer** (`owner_id` = their employee). The person who created the request **may** approve it |
| every other entity — **four-eyes rule** | yes unless the record is the user's own (`created_by = me`, or `employee_id` / `owner_id` = their employee) |

**`decide`** — `POST /records/{type}/{id}/decision {decision: "approve" | "reject", note?: string ≤ 1000}`
(`RecordController.php:122-132`; `RecordService.php:463-508`):

| # | Check | HTTP | Message |
|---|---|---|---|
| 1 | the entity has no `approval` | 404 | "This record type has no approvals." |
| 2 | `approve` access is not `all` | 403 | "You do not have permission to approve these records." |
| 3 | status is not the pending index | 409 | "This record is no longer awaiting a decision." |
| 4 | `mayDecide` is false (same message for approve and reject) | 403 | "You cannot approve your own request." |
| 5 | **race protection**: inside the transaction the status is re-read under a row lock; if it is no longer pending | 409 | "This record is no longer awaiting a decision." — "only the first decision wins" |
| 6 | write status (approve or reject index), `updated_by`, `lock_version + 1` | — | — |
| 7 | hook `decided()` — a failure here is a 422 and **rolls the decision back** (leave balance §6.3, ad-platform budget §6.7) | 422 | per hook |
| 8 | audit `approve` / `reject` with `{note}` when a note was given | — | — |
| 9 | notifications "Approved · {name}" / "Rejected · {name}" (recipient's language), priority 1, email kind `decision`: the creator's account, then the `employee` and the `owner` of the record — each person once; the acting user is never notified | — | — |

How a decision can be reached, per entity family **[V]**:

| Family | Approve | Reject |
|---|---|---|
| no transitions, approval `{pending 1, approve 2, reject 3}` (proposals, contracts, requirements, milestones, timesheets, acceptance, maintenance, expenses, budgets, ledger, leave, payroll, reviews, governance, budgetChanges) and `runs` `{0, 2, 3}` | `/decision` only (a `PATCH` to 2 is status guard 4; `/transition` is 404) | `/decision` only |
| `changes` `{pending 2, approve 3, reject 1}` | `/decision`, or `/transition {status: 3}` from 2 (audited as `approve`; pinned by `tests/Feature/ApprovalIntegrityTest.php:17-43`) | `/decision`, or `/transition {status: 1}` from 2 |
| `creative`, `videos` `{pending 2, approve 3, reject 1}` | **`/decision` only** — 2→3 is not in the catalog transitions (`2 → [1]`), so `/transition {status: 3}` is 422 "This stage transition is not allowed." | `/decision`, or `/transition {status: 1}` from 2 |

> Correction to the earlier notes: they stated that leaving stage 2 of a design / video request is a decision
> "whether called through `/decision` or `/transition`" for both directions. The catalog only lists `2 → 1`, so
> **approval (2→3) is reachable only through `/decision`**; the test (`tests/Feature/RequesterApprovesTest.php:34`)
> also uses `/decision`. **[V]**

### 4.11 Comments — `POST /records/{type}/{id}/comments {body}` **[V]**

| Rule | Detail | Source |
|---|---|---|
| Access | only view access to the record (through `find`) | `RecordController.php:134-140` |
| Body | required string ≤ 2000, trimmed | `RecordController.php:136`; `RecordService.php:515` |
| Not enabled for the entity | 404 "Comments are not enabled for this record type." | `RecordService.php:512-514` |
| Success | **201** `{data: {id, body, user: {id, name} \| null, created_at}}`; audit `comment` | `RecordController.php:139`; `RecordService.php:516` |
| Notification | "New comment · {name}" to the record's `owner` unless the commenter is that employee; priority 1; no email | `RecordService.php:517-519` |
| Reading | detail payload `comments`: up to 100, or `null` when the entity has no comments | `RecordService.php:587-589` |
| Edit / delete | no endpoint exists | `routes/api.php:135-146` |

Entities with `comments: true` (16): `clients`, `projects`, `tasks`, `leads`, `deals`, `proposals`, `contracts`,
`requirements`, `changes`, `milestones`, `risks`, `incidents`, `tickets`, `creative`, `videos`, `budgetChanges`.

### 4.12 The `abilities` object (`RecordService.php:565-599`) **[V]**

Returned in every record-detail payload (GET, create, update, transition, decision):

| Flag | Exact computation |
|---|---|
| `edit` | (`edit` access is `all`, or it is `own` and `isOwn`) **AND** (the record is not frozen for this user **OR** the user's `approve` access is `all`). "Frozen for this user" = not Super Admin and §4.5 frozen |
| `delete` | (`delete` access is `all`, or it is `own` and `isOwn`) **AND** not frozen for this user |
| `approve` | the entity has an approval **AND** status = pending index **AND** `mayDecide` |
| `transitions` | `[]` unless the entity has `transitions` **and** `edit` access is `all`; otherwise `transitions[status]` minus every target that is a decision when `approve` is false |
| `comment` | the entity's `comments` flag — independent of the user and of the record |

What the flags do **not** tell the client **[V]** (the server still enforces these; the app must handle the error):

| Situation | Flag says | Server answers |
|---|---|---|
| own-mode requester, request already **rejected** (not frozen) | `edit: true`, `delete: true` | 422 `status` "This request was already decided…" / 409 on delete (§4.4 rule 1, §4.8 rule 3) |
| approver on a frozen record | `edit: true` | only "return to pending" is accepted (§4.5) |
| record referenced elsewhere, or the user's own account | `delete: true` | 409 (§4.8 rules 2, 5) |
| `creative` / `videos` at stage 2 | `transitions: [1]` only when `approve` is true (it *is* the reject move), `[]` for the doer | approve is offered only through `approve: true` → `/decision` |
| own-mode users (edit = `own`) on staged entities | `transitions: []` | status can still be changed by `PATCH` where §4.4 allows it |

**[R]** Render buttons strictly from `abilities`, treat `transitions` as "ordinary moves plus the reject move when
I may decide", and always surface the server's 422 / 409 message.

Other parts of the detail payload: `related` — for each viewable entity referencing this record, up to 25 latest
rows `{type, field, count, more (count == 25), items[brief]}` (`:531-550`); `activity` — §8; `warnings` — non-blocking
strings from the hook (§6.2).

---

## 5. Approvals

### 5.1 Entities with an approval (19) **[V]** (catalog dump)

"Default approvers" = roles whose **default** matrix has `approve` on the entity's module (§2.3), plus Super Admin;
it is derived, not stored, and changes with the live matrix.

| Entity | Module | pending | approve | reject | Transitions | Frozen on approval | Self-service | Requester approves | Default approvers |
|---|---|---|---|---|---|---|---|---|---|
| `proposals` | sales | 1 | 2 | 3 | — | | | | ceo, sales_manager |
| `contracts` | clients | 1 | 2 | 3 | — | | | | ceo, sales_manager |
| `changes` | clients | 2 | 3 | 1 | yes | | | | ceo, sales_manager |
| `requirements` | projects | 1 | 2 | 3 | — | | | | ceo, pm |
| `milestones` | projects | 1 | 2 | 3 | — | | | | ceo, pm |
| `timesheets` | projects | 1 | 2 | 3 | — | **yes** | **yes** | | ceo, pm |
| `acceptance` | projects | 1 | 2 | 3 | — | | | | ceo, pm |
| `maintenance` | support | 1 | 2 | 3 | — | | | | ceo |
| `creative` | am | 2 | 3 | 1 | yes | | | **yes** | ceo, account |
| `videos` | am | 2 | 3 | 1 | yes | | | **yes** | ceo, account |
| `expenses` | finance | 1 | 2 | 3 | — | **yes** | **yes** | | ceo |
| `budgets` | finance | 1 | 2 | 3 | — | **yes** | | | ceo |
| `ledger` | finance | 1 | 2 | 3 | — | **yes** | | | ceo |
| `leave` | hr | 1 | 2 | 3 | — | **yes** | **yes** | | ceo |
| `payroll` | hr | 1 | 2 | 3 | — | **yes** | | | ceo (entity is `restricted` to super + ceo) |
| `reviews` | hr | 1 | 2 | 3 | — | | | | ceo |
| `runs` | ai | **0** | 2 | 3 | — | | | | ceo |
| `governance` | ai | 1 | 2 | 3 | — | | | | ceo |
| `budgetChanges` | marketing | 1 | 2 | 3 | — | **yes** | | | ceo, account |

Totals: 19 with approval · 7 frozen on approval · 3 self-service · 2 requester-approved. With the default
matrix the CEO is the **only** non-super approver for finance, HR, AI and maintenance records, and the four-eyes
rule stops the CEO from approving records about, owned or created by themselves — those need a Super Admin. **[I]**

### 5.2 How the approvals inbox selects rows (`app/Erp/Approvals.php`) **[V]**

For every entity with an `approval` where the user's `approve` access is `all` (`:44-48`):

1. start from `RecordQuery::base(type, user)` — the user's normal **view scope** applies (`:49`);
2. keep rows whose status = the entity's pending index (`:49`);
3. four-eyes mirrored in SQL, NULL-safe so unowned rows still show (`:50-67`):
   - Super Admin: no filter;
   - `requesterApproves` entities: exclude rows where `owner_id` = the user's employee (only when the account has an employee);
   - every other entity: exclude rows where `created_by` = the user, and — when the account has an employee — rows
     where `employee_id` or `owner_id` (for fields the entity has) = that employee.

| Consumer | Behaviour | Source |
|---|---|---|
| `GET /approvals` | up to 200 rows: per type the latest by `updated_at`, merged, sorted newest first. Row = brief `{type, id, code, name, status, date}` + `updated_at`, `amount` (the `amount` field, or `total` for proposals, else null), `requester` (creator's user id), `requester_name` (deleted users included) | `Approvals.php:12-27`; `WorkspaceController.php:101-113`; `RecordPresenter.php:132-142` |
| `GET /counts` | `{notifications: unread count, approvals: Approvals::count}` — one `COUNT` per approvable type | `WorkspaceController.php:151-159`; `Approvals.php:30-38` |
| `GET /home` | `pending` = the same count; `recommended` for `collection=approvals` = first 3 | `WorkspaceController.php:26`, `:51` |
| Daily digest | up to 8 pending approvals with total counts (§7.3) | notes |

The inbox therefore never offers a row the user would be refused on (same rule as `mayDecide`), whereas the
"Approval needed" **notification** is sent to every approver-role member without the four-eyes filter (§7.1 row 3,
§12.3).

---

## 6. Business rules per domain

Rules in this section are implemented in `app/Erp/Hooks/*` and a few controllers. All failures are **422** on the
stated field unless a status is given. **[V]** throughout unless tagged otherwise.

### 6.1 Hook mechanism and registry

`RecordService` calls one hook object per entity type (`app/Erp/Hooks/Registry.php:7-40`; `NullHooks` for the rest):

| Method | Called | In transaction |
|---|---|---|
| `validate(after, existing, user)` | step 9 of §4.1 | no |
| `saving(&columns, after, existing, user)` | step 11 of §4.1 | yes |
| `saved(record, existingSnapshot, user)` | step 13 of §4.1 | yes |
| `transitioned(record, from, user)` | non-decision transitions (§4.9) | yes |
| `decided(record, approved, user)` | decisions (§4.10) — also when reached through `/transition` | yes |
| `deleted(record, user)` | after the soft delete (§4.8) | yes |
| `warnings(record)` | detail payload `warnings` (non-blocking) | — |
| `pullMeta()` | `meta` of create / update responses | — |

| Entity type | Hook class | Rules |
|---|---|---|
| `folders` | FolderHooks | owner defaults to the actor's employee on create; Drive folder sync after commit when Drive is connected (`FolderHooks.php:12-24`) |
| `leads` | LeadHooks | §6.6 |
| `projects` | ProjectHooks | §6.6 |
| `invoices`, `payments`, `ledger`, `budgetChanges` | InvoiceHooks, PaymentHooks, LedgerHooks, BudgetChangeHooks | §6.5 |
| `payroll` | PayrollHooks | §6.4 |
| `leave` | LeaveHooks | §6.2 |
| `deals`, `proposals` | DealHooks, ProposalHooks | §6.6 |
| `tickets`, `incidents` | TicketHooks | §6.8 |
| `attendance` | AttendanceHooks | §6.3 |
| `timesheets`, `allocations` | TimesheetHooks, AllocationHooks | §6.7 |
| `tasks`, `escalations`, `creative`, `videos` | AssignmentHooks | assignment notification (§7.1 row 1) |
| `users` | UserHooks | §6.9 |
| `notifications` | NotificationHooks | `read_at` = now (kept if already set) when status = 1, else null (`NotificationHooks.php:10-13`) |
| `flows`, `runs` | FlowHooks, RunHooks | AI workflows: new flow gets an empty graph; a decided run resumes or records the rejection (`FlowHooks.php:11-16`, `RunHooks.php:12-28`) — not mobile scope |

### 6.2 Leave (`app/Erp/Hooks/LeaveHooks.php`)

Server configuration (`config/erp.php:60-65`) — **not exposed to any client**:

| Config key | Env | Default |
|---|---|---|
| `erp.leave.weekend` | `ERP_WEEKEND` | `5,6` (Carbon `dayOfWeek`, 0 = Sunday → Friday + Saturday) |
| `erp.leave.holidays` | `ERP_HOLIDAYS` | empty; comma-separated `Y-m-d` |
| `erp.leave.casual_per_request` | `ERP_CASUAL_PER_REQUEST` | 2 |
| `erp.leave.casual_per_year` | `ERP_CASUAL_PER_YEAR` | 6 |

| Rule | Detail | Source |
|---|---|---|
| Type | field `category` (enum `leaveType`); `null` is stored as 0 Annual. Only Annual (0) and Casual (1) deduct from the balance | `:23-35`, `:111-114` |
| Working days | `days` = number of days in the inclusive range `date … end` that are neither a weekend day nor a holiday; 0 when a date is missing or `end < date`. Whole numbers only (no half days). Recomputed and stored on **every** save; returned as `data.days` | `:38-53`, `:115`; `RecordPresenter.php:214` |
| Validation 1 | range longer than 365 days → `end`: "A leave request cannot be longer than a year." (any status) | `:59-61` |
| Validation 2 | statuses other than 1 Pending / 2 Approved are **not checked further** (drafts and rejected may overlap) | `:62-65` |
| Validation 3 | `days <= 0` → `end`: "The selected dates contain no working days." | `:68-71` |
| Validation 4 | overlap with another request of the same employee in status 1 or 2 (`date <= to AND end >= from`) → `date`: "This overlaps another leave request for the same employee." | `:76-78` |
| Validation 5 | Casual: `days > casual_per_request` → `end`: "Casual leave is limited to :days days at a time."; then `used` (other casual requests in status 1/2 starting in the same year) `+ days > casual_per_year` → `category`: "Casual leave is limited to :days days a year (:used already used or requested)." | `:80-90` |
| Validation 6 | Annual / Casual **and** status 1 Pending: `days + reserved > balance` → `end`: "Not enough leave balance: :days days requested, :left available." where `balance = employees.leave_balance` (plus this request's own `deducted` when an approved request is being reopened), `reserved` = days of the employee's other pending annual / casual requests, `left = max(0, balance − reserved)` | `:93-106` |
| Approval | `decided(true)` locks the employee row; `days > leave_balance` → `status`: "Not enough leave balance to approve: :days days requested, :left available." and the decision is rolled back (status stays 1); else `leave_balance -= days` (2 dp), employee `lock_version + 1`, `leave_requests.deducted = days` | `:138-143`, `:152-168` |
| Direct save by Super Admin to / within Approved | if days, category or employee changed: credit the old deduction then debit without a balance check (the balance can go negative **[I]**) | `:119-136` |
| Reopen (2 → 1 by an approver, §4.5) | credits exactly the stored `deducted`, sets it to 0. Requests approved before the policy have `deducted = 0`, so nothing is returned | `:130-132`, `:171-186` |
| Delete of an approved request | credits the deduction; non-super users cannot delete approved leave at all (§4.8 rule 4) | `:145-150` |
| Audit | every balance change is logged on the **employee**: action `leave-deducted` / `leave-returned`, module `employees`, changes `{leaveBalance: {from, to}, leave: {from: null, to: <leave code>}}` | `:188-200` |
| Self-service | §4.2 (forced employee), §4.4 rule 1 and §4.8 rule 3 (no edit / delete once decided) | — |
| Side effects | approved leave blocks check-in (§6.3), shows as `leave` on the attendance board and in points | `AttendanceController.php:152-158`; `Discipline.php:233-242` |

Pinned by `tests/Feature/CompanyPoliciesTest.php:35-117`. `deducted` is **not** exposed by the presenter.
`employees.leave_balance` is returned only inside the `employees` record (module `hr`); no other endpoint exposes
it (grep of `app/`), so an employee without `hr`/`view` cannot read their own balance — they only learn `:left`
from the 422 message. **[V by grep / I consequence]** → §12.4, §13.

### 6.3 Attendance

#### Punch — `app/Http/Controllers/Api/AttendanceController.php`

| Rule | Detail | Source |
|---|---|---|
| Time | **server clock only**, converted to the `timezone` setting; the client never sends a time. `check_in` / `check_out` stored as `H:i` | `:256-259` |
| Request | `POST /attendance/punch {action: "in" \| "out" (required), employee?: 26 chars, lat?: −90…90, lng?: −180…180, accuracy?: ≥ 0}`; route throttle 20/min | `:119-126`; `routes/api.php:75` |
| Shift and grace | late threshold `late_after = shift_start + late_grace_minutes`, capped at 23:59. A check-in is **Late (status 1)** when `time > late_after` (string compare on `H:i`); exactly on the threshold is on time | `Discipline.php:75-81`; `AttendanceController.php:162` |
| Cut-off | self check-in refused when `time > checkin_cutoff` → `action`: "Check-in closed at :time. Ask HR to record your attendance." HR recording for someone else is not limited | `:143-148` |
| Who | everyone punches for themselves; sending `employee` needs attendance `edit` = `all`, else **403** "You can only record your own attendance."; no linked employee → `employee`: "Link your account to an employee profile first."; inactive employee → `employee`: "The employee is not active." | `:202-218` |
| Office network | setting `attendance_networks` (IPs / CIDR). Empty networks **and** empty office location → allowed anywhere. Request IP inside a network → allowed | `:274-300`, `:308-311` |
| GPS geofence | outside the network: no office location → `action`: "Check-in and check-out only work from the office network."; office set but no `lat`/`lng` → `action`: "Allow location access so we can confirm you are at the office."; `tolerance = min(50, max(0, accuracy))`; `distance > radius + tolerance` → `action`: "You are :distance m from the office. Check-in works within :radius m." Distance = haversine, earth radius 6 371 000 m; radius = `max(20, office_radius_m)`. Applies to both `in` and `out`, self-service only | `:274-300`; `Discipline.php:114-122`, `:156-163` |
| Check-in | approved leave covering today, or today's record in status 2 → `action`: "Approved leave is active today."; already checked in → `action`: "Already checked in."; an existing empty record for today is filled instead of creating a second one; otherwise a record is created with a code from the sequence and name `"Shift · {date}"` | `:151-179` |
| Check-out | closes today's open record, or **yesterday's** when the shift crossed midnight (`now < check-in` and overnight length ≤ 14 h); otherwise `action`: "No open shift." | `:180-186`, `:229-248` |
| What is stored | `employee_id`, `date`, `check_in`, `check_out`, `status`, `check_in_distance`, `check_out_distance` (metres, nullable). **Coordinates are never stored** | `:267-270`; `database/migrations/2026_11_16_000100_attendance_discipline.php:28-31` |
| Audit | `punch-in` / `punch-out`, module `attendance`, changes `{time, distance?}` | `:187` |
| Idempotency | header `Idempotency-Key` (≤ 64 chars) → key `punch:{action}:{key}` per user; a replay returns the stored JSON with 200. Keys older than 2 days are purged daily | `:128-136`, `:193-197`; `routes/console.php:81` |
| `GET /attendance/today` | `employee`, `record` (the open overnight shift or today's row), `on_leave`, `shift_start`, `late_after`, `cutoff`, `network_ok` (null = anywhere, false = outside the office network), `geofence` (`{radius}` or null — never coordinates), `points_enabled`, `server_time`, `timezone` | `:30-54` |
| `GET /attendance/board?date=` | attendance view = `all` (else 403); per active employee the state `leave \| late \| present \| off \| pending \| absent` (that precedence) with counts | `:60-115` |

Manual attendance records through the records API (`AttendanceHooks.php`): `checkOut` without `checkIn`, or an
implausible pair → `checkOut`: "Check the punch times." (plausible = `out >= in`, or an overnight shift of at most
`MAX_SHIFT_HOURS = 14` hours); one record per employee per date → `date`: "This employee already has a record for
that date." (`:16-32`, `:45-55`).

#### Attendance points / discipline — `app/Erp/Discipline.php`, `app/Http/Controllers/Api/DisciplineController.php`

**Day colour** — first match wins (`Discipline.php:272-281`):

| # | State | Condition |
|---|---|---|
| 1 | `none` | date before `max(employee join date, scoring start)` |
| 2 | `future` | date after today |
| 3 | manual colour | the latest adjustment `green \| red \| black \| excused` for that day |
| 4 | `leave` | approved leave covers the day, or the attendance record has status 2 |
| 5 | `off` | weekend (`erp.leave.weekend`) or holiday (`erp.leave.holidays`) |
| 6 | `green` / `red` | a record with a check-in: `red` when its status is 1 (late), else `green` |
| 7 | `pending` | today and the clock is ≤ `absentAfter` (= cut-off, else the late threshold) |
| 8 | `black` | absent |

Scoring start = `points_from` if set, else the earliest attendance record date, else today
(`Discipline.php:88-97`). When points are switched on with an empty `points_from` the settings endpoint writes
today into it (`SystemController.php:133-138`).

**Totals per employee and period** (`Discipline.php:260-308`): `workdays` = working days that are not `none` and
not on approved leave (future days count); `bonus` = (# `plus` adjustments) − (# `minus`); `points` =
`max(0, green + bonus)`; `target` = `reward_target`, or `workdays` when it is 0. `excused` is counted separately,
neither green nor penalised.

**Money** (`Discipline.php:314-350`):

```
absenceEach = (absence_penalty_mode == 'day') ? (dayWage ?? 0) : absence_penalty
late        = red   × late_penalty
absence     = black × absenceEach
gross       = round(late + absence, 2)
cap         = (penalty_cap_days > 0 && dayWage) ? round(penalty_cap_days × dayWage, 2) : null
penalty     = cap !== null ? min(gross, cap) : gross
clean       = (red + black == 0)
eligible    = reward_amount > 0 && target > 0 && points >= target && (clean || !reward_clean_only)
reward      = eligible ? reward_amount : 0
reward_status = 'off'    if reward_amount <= 0
              | 'earned' if eligible
              | 'lost'   if (reward_clean_only && !clean) || period already closed (to < today)
              | 'open'   otherwise
missing_wage = dayWage == null && (mode == 'day' || penalty_cap_days > 0)
```

| Rule | Detail | Source |
|---|---|---|
| Disabled | `points_enabled` false → `money = {enabled: false, day_wage}` only | `Discipline.php:327-329` |
| Response keys when enabled | `enabled, day_wage, late, absence, gross, cap, capped, penalty, reward, reward_status, missing_wage` | `Discipline.php:314-350` |
| A day's pay | latest non-deleted, non-rejected payroll entry with `base > 0` → `base / 30`; else `employees.rate × work_hours_per_day` (rate > 0); else null | `Discipline.php:359-379` |
| Who sees amounts | Super Admin, anyone with payroll view = `all`, and the employee for their own month; otherwise `money` is reduced to `{enabled, reward_status}` and team totals drop `penalty` / `reward` | `DisciplineController.php:44-51`, `:75-77`, `:200-203` |
| `GET /attendance/points?month=Y-m` | attendance view = `all`: `month, from, to, rules, money, can_adjust, days[], rows[], totals` | `DisciplineController.php:26-64` |
| `GET /attendance/points/{employee}?month=Y-m` | self, or attendance view = `all`; else 403 "You can only see your own attendance." → `…, row, adjustments[]` | `DisciplineController.php:67-100` |
| `rules` payload | `enabled, shift_start, late_after, cutoff, late_penalty, absence_mode, absence_penalty, cap_days, reward_target, reward_amount, reward_clean_only, hours_per_day, geofence {radius} \| null, weekend[], from` | `Discipline.php:50-72` |
| Adjustments | `POST /attendance/adjustments {employee, date (Y-m-d), action, reason (3…500)}`; `action` ∈ `green, red, black, excused` (colour) or `plus, minus` (points). Needs attendance `edit` = `all` (403) | `DisciplineController.php:107-112`; `app/Models/AttendanceAdjustment.php:20-23` |
| Adjustment guards | own points → **403** "You cannot change your own attendance points."; future date → `date`: "Points can only be changed for today or earlier."; before the join date → `date`: "This day is before the employee started."; before scoring start → `date`: "Points start counting on :date."; an **approved payroll entry covers the day** → `date`: "Payroll for this day is approved, so its points are final."; inactive employee → 422 `employee` | `DisciplineController.php:165-182`; `Discipline.php:382-386` |
| Adjustment effects | soft-deletable row; audit `points-{action}` (module `hr`, record = employee id, changes `{date, action, reason}`); notification to the employee (§7.1 row 6). `DELETE /attendance/adjustments/{id}` → soft delete, audit `points-undo`, notification | `DisciplineController.php:126-153` |
| Payroll link | §6.4 | — |

Setting keys, defaults and ranges are in §9. Pinned by `tests/Feature/AttendancePointsTest.php`.

### 6.4 Payroll (`app/Erp/Hooks/PayrollHooks.php`)

| Rule | Detail | Source |
|---|---|---|
| Deductions ≤ gross | `deductions > base + allowances` → `deductions`: "Deductions exceed gross pay." | `:29-32` |
| One entry per employee per period | another non-deleted entry of the same employee with status ≠ 3 (Rejected) and `date <= to AND end >= from` → `date`: "This employee already has a payroll entry for this period." Skipped when employee / date / end is missing or this entry is itself Rejected | `:34-49` |
| Attendance figures | on every save unless the entry is Approved: `attendance_penalty` and `attendance_reward` are recomputed for the period with the entry's own day wage `base / 30`; both are `null` when points are disabled, the employee is missing or the period is invalid | `:52-61`, `:74-87` |
| Freeze at approval | recomputed once more in `decided(approved)` and then frozen with the record (§4.5); approved payroll also freezes the points of the covered days (§6.3) | `:64-71` |
| Net pay | **not computed or stored by the server** — see §11 | `resources/js/components/records/record-sheet.tsx:306` |
| Visibility | `restricted: ["super","ceo"]`; everyone else `view = own` only (§1.2 rule 4); no picker (403); audit values redacted (§8); "Approval needed" notifications only to restricted roles (§7.1 row 3) | `Permissions.php:131-135`; `RecordController.php:149`; `Audit.php:68-72`; `Notifier.php:82-86` |
| Decision | four-eyes: nobody approves the entry about themselves or one they created (§4.10) | `RecordService.php:207-224` |
| Columns | `attendance_penalty`, `attendance_reward` decimal(14,2) nullable, exposed in `data` | `RecordPresenter.php:216-219` |

### 6.5 Finance

#### Invoices ↔ payments (`app/Erp/InvoiceBalance.php`, `InvoiceHooks.php`, `PaymentHooks.php`)

| Rule | Detail | Source |
|---|---|---|
| Payments that count as received | statuses `[0 Active, 2 Completed]`; 1 Pending and 3 Archived never count and skip every check below | `InvoiceBalance.php:11-20`; `PaymentHooks.php:44-46` |
| Line and document totals | line total = `round(qty × price, 2)`; document `total` = Σ, rounded to 2 dp; written to `invoices.total` / `proposals.total` on every save that sends `items` | `InvoiceBalance.php:23-31`; `RecordService.php:320-343` |
| Derived status | after every invoice save, payment save (new **and** previous invoice) and payment delete: if status ≠ 0 → `3 Paid` when `paid > 0 && paid >= total`; `2 Partially paid` when `paid > 0`; else `1 Issued`. Draft stays Draft. A change bumps `lock_version` | `InvoiceBalance.php:43-60`; `InvoiceHooks.php:51-54`; `PaymentHooks.php:28-40` |
| Presenter extras | `total`, `paid`, `outstanding = max(0, round(total − paid, 2))` | `RecordPresenter.php:189-193` |
| Status by hand | only 0 or 1; 2 / 3 → `status`: "Paid states are calculated from recorded payments." Invoices have no `transitions` and no approval: Draft ↔ Issued is an ordinary edit | `InvoiceHooks.php:23-26` |
| Total vs payments | `paid > lineTotal + 0.001`, or `paid > 0` while status is 0 → `items`: "Invoice total or status conflicts with existing payments." (checked in `validate` and again in `saving` under a row lock) | `InvoiceHooks.php:30-49` |
| Project / client | the invoice's project must belong to its client → `project`: "The selected project belongs to another client." | `InvoiceHooks.php:19-22` |
| Recognition | a Draft forces `recognized = false` | `InvoiceHooks.php:38-40` |
| Payment acceptance | only for collecting statuses: the invoice must exist, must not be Draft and `amount > 0` → else `invoice`: "Payments can only be recorded against an issued invoice."; `round((others + amount) × 100) > round(total × 100)` → `amount`: "The payment is more than what is left on the invoice: :remaining." (`remaining = number_format(max(0, total − others), 2)`); re-checked inside the transaction with the invoice row locked | `PaymentHooks.php:19-26`, `:42-60` |
| Payment picker | `GET /records/invoices/options?status=1,2` | `tests/Feature/QaReportFixesTest.php:36-43` |

#### Journal entries (`ledger`, `LedgerHooks.php:16-38`)

Draft (status 0) may be incomplete. Any other status requires: `date` → "Enter the entry date."; `amount > 0` →
`amount`: "A journal entry needs an amount greater than zero."; `debit` → "Enter the debit account."; `credit` →
"Enter the credit account."; debit ≠ credit (case-insensitive, trimmed) → `credit`: "The debit and credit accounts
must be different." Accounts are free text; one amount, one debit and one credit account. Posted (approved) entries
are frozen (§4.5); the maker cannot approve their own (§4.10). **There is no reversing-entry feature** — see §12.2.

#### Budgets, budget change requests, expenses

| Entity | Rules |
|---|---|
| `budgets` | no hook; catalog only: approval `{1,2,3}` + frozen on approval |
| `budgetChanges` | created by the server (`CampaignControl::setBudget`) when a new daily budget exceeds `current × (1 + limit/100) + 0.001`, `limit = config('erp.ads.budget_increase_limit')` (env `ERP_ADS_BUDGET_LIMIT`, default 20 %). Created directly at Pending → approvers notified; the API answers **202** `{applied: false, message, request: {id, code}}`. Smaller changes apply immediately. `amount` = current budget (always overwritten from `campaigns.daily`), `target` = requested budget. Create guards: `campaign`: "Pick a Meta campaign that has its own daily budget."; `target`: "The daily budget must be more than zero." On approval the budget is pushed to the ad platform in the same transaction; a platform refusal → `decision`: "Meta did not accept the new budget: :reason" and the approval is rolled back (`app/Erp/Ads/CampaignControl.php:66-96`, `:595-617`; `BudgetChangeHooks.php:23-50`; `AdsController.php:112-121`) |
| `expenses` | no hook; catalog: required `amount`, `date`; approval + self-service + frozen on approval. Approved expenses are the "direct cost" in costing (`Metrics.php:78`) |

Derived finance figures (`Metrics::financial`, `app/Erp/Metrics.php:63-84`; `InsightController.php:45-67`) are read
models: `billed`, `recognized`, `outstanding`, `collected`, `labor` (approved timesheet hours × employee `rate`),
`direct` (approved expenses), `cash = collected − direct`, `profit = recognized − labor − direct`, per-project
costing with `variance` and `margin`, receivables aging buckets current / 1–30 / 31–60 / 61+ days
(`Metrics.php:356-370`). Costing needs finance view or projects approve.

### 6.6 Sales

| Rule | Detail | Source |
|---|---|---|
| Lead email | unique among non-deleted leads, case-insensitive, trimmed; empty skips the check → `email`: "Another lead already uses this email." | `LeadHooks.php:16-29` |
| Lead warning | no email and no phone → warning "Add a phone number or an email to reach this lead." | `LeadHooks.php:31-36` |
| Lead stages | any stage → any other stage (§4.9) | catalog |
| Lead → deal | **no conversion exists in the server** (§12.2). A deal is an ordinary record that requires `lead` and `amount` | catalog; `Metrics.php:208-218` |
| Meta lead-form leads | synced every 10 minutes; known `meta_lead_id` skipped; a match by phone (last 9 digits, ≥ 8 digits) or email is **linked**; otherwise inserted directly (status 0, channel 6 Facebook / 7 Instagram, owner = setting `ads_lead_owner`, else the first active `sales` user's employee, else `sales_manager`). Owner notified only when the lead is younger than 6 hours. Bypasses `RecordService` (no audit, no LeadHooks) **[I]** | `app/Erp/Ads/LeadSync.php:29-30`, `:72-137`; `routes/console.php:98-102` |
| Deal probability | `PROBABILITY = [10, 25, 40, 60, 80, 100, 0]` for stages 0…6. Create without a probability → table value. Any save with status ≥ 5 → forced 100 (Won) / 0 (Lost). Edit that changes the stage without changing the probability (2 dp) → table value; a probability changed together with the stage is kept. `transition` → always the table value | `DealHooks.php:11-39` |
| Deal stages | §4.9; skipping stages → "This stage transition is not allowed."; new deals must start at 0 | `RecordService.php:178-183` |
| Weighted forecast | Σ `amount × probability / 100` over open deals (status < 5) — a read model | `Metrics.php:116` |
| Proposal versioning | on update only. "Changed" = line items differ after normalisation (trimmed name, int qty, price at 2 dp), or `due`, `client`, `deal`, `name` (trimmed) or `notes` (trimmed, empty = null) differ, or the `attachment` file was swapped. When changed: a snapshot of the **previous** state `{name, items, due, client, deal, attachment, status, total, at, by}` is appended to `versions`, and a proposal that would stay Approved (2) is forced back to Pending (1) — approvers are notified again **[I for the re-notification]**. Presenter exposes `total` and `versions` | `ProposalHooks.php:18-90`; `RecordPresenter.php:194` |
| Contract / project / client | a project's contract must belong to the project's client → `contract`: "The selected contract belongs to another client."; an invoice's project must belong to the invoice's client (§6.5). Pickers are narrowed with `GET /records/contracts/options?where[client]=<id>` (only `ref` fields are honoured in `where`) | `ProjectHooks.php:12-21`; `RecordController.php:164-170` |
| Contracts | no hook; catalog: required client, date, end, amount; approval `{1,2,3}`; `end >= date` (§4.3) | catalog |
| Services price list | no hook; required `price` | catalog |

### 6.7 Projects / engineering

| Rule | Detail | Source |
|---|---|---|
| Tasks | required `project`, `owner`; 3 stages, any-to-any (§4.9); no approval; `attachment` is a multi-file field (≤ 20, §4.6); assignment notification (§7.1 row 1); visibility §3 | catalog; `AssignmentHooks.php:13-25` |
| Sprints | no hook, no workflow. Picker narrowed with `GET /records/sprints/options?where[project]=<id>`. The server does **not** enforce that a task's sprint belongs to the task's project **[V: no code; I: unenforced]** | `tests/Feature/FoldersSprintsLeadsTest.php:28-41` |
| Timesheets | required employee, project, hours, date; `0 < hours <= 24` → `hours`: "Hours must be between 0 and 24."; approval `{1,2,3}`, self-service, frozen on approval; forced employee (§4.2). Approved hours × employee `rate` = labour cost | `TimesheetHooks.php:10-16`; `Metrics.php:73-77` |
| Allocations | required project, employee. Warning only (never an error): Σ `allocation` over the employee's Active (status 0) allocations > 100 → "Employee is allocated above 100% across active assignments." Capacity view: `available = max(0, 40 − Σhours)`, `overallocated = Σallocation > 100` | `AllocationHooks.php:11-21`; `InsightController.php:110-126` |
| Simple work statuses | migration `2026_11_24_000200_simple_work_statuses.php` collapsed tasks to 3 stages (old→new `0→0, 1→0, 2→1, 3→1, 4→1, 5→1, 6→1, 7→2`) and design / video requests to 4 (`0→0, 1→0, 2→1, 3→2, 4→2, 5→3, 6→3`). There is no QA step in the task workflow any more. Several places still use the old indexes — §12.1 | migration `:13-15` |
| Design / video requests ("requester approves") | the doer (`owner`) moves the request with `/transition`, straight 0→2 ("In review") is allowed and notifies approvers; leaving stage 2 is a decision (§4.10): approve only through `/decision`, reject (2→1) through `/decision` or `/transition`; the doer gets `abilities.approve = false` and 403 on `/decision`; the creator may approve; 3→1 reopens a completed request as an ordinary transition | `tests/Feature/RequesterApprovesTest.php:22-34`; §4.10 |
| Change requests | staged approval `{pending 2 (Quoted), approve 3, reject 1}`; 0→1 is an ordinary step although 1 is the reject index; without approve permission → 403 and the decision moves are missing from `abilities.transitions` | `tests/Feature/ApprovalIntegrityTest.php:17-43` |
| Milestones, requirements, acceptance | approval `{1,2,3}` only, no hook | catalog |
| QA records (`qa`) | `release` stages, no hook, no transitions, no approval | catalog |
| PM dashboard | `GET /dashboards/pm?task_view=due\|overdue\|all`: active projects (status 1, 2, 3), total / completed (status 2) / overdue (status ≠ 2 and `due < today`) tasks | `app/Erp/ProjectManagerDashboard.php:17-93` |

### 6.8 Service desk

| Rule | Detail | Source |
|---|---|---|
| Ticket workflow | §4.9. Incidents and escalations use the same stage list **without** transitions (status changed by ordinary edit) | catalog |
| Resolution date | `RESOLVED = 4`: on save or transition into status ≥ 4 with no `end` → `end = today`; on reopening (≥ 4 → < 4) `end` is cleared unless the same request sets a different `end` (re-sending the old date still clears it) | `TicketHooks.php:16-27`, `:43-52` |
| Assignment | notification to the new owner (§7.1 row 2) | `TicketHooks.php:29-41` |
| SLA | **no server logic** (§12.2): `sla` policies and the ticket's `sla` reference and `due` date are plain fields | grep of `app/` |
| "Overdue" | read models only: KPI "Overdue open tickets" = status < 4 and `due < today`; daily reminder; digest | `Metrics.php:246`; `routes/console.php:61`; `Digest.php:15` |
| Escalations | manual entity; the only rule is the assignment notification — **no automatic escalation** | `Registry.php:26` |
| Unified inbox | reply needs messages `create` = `all`; text ≤ 1000 chars for Messenger / Instagram, 4000 otherwise and for internal notes; `Idempotency-Key` supported; a connected conversation's `channel` cannot change (§4.1 step 5); inbound messages dedupe by provider id and reopen a thread whose status ≥ 4; inbound messages create **no** user notification | `InboxController.php:71-93`; `InboundMessages.php:20-77` |

### 6.9 Users and accounts

| Rule | Detail | Source |
|---|---|---|
| Account states | `status` uses stage list `active`; **0 Active is the only state that may sign in** | `app/Models/User.php:29-30` |
| Suspended at sign-in | `status = 0` is part of the credentials, so a suspended account gets the same 422 as a wrong password: `email`: "These credentials do not match our records." | `AuthController.php:111-116` |
| Suspended / deleted while signed in | next call → **401** `{message: "Your account is not active."}` for cookies and tokens alike | `app/Http/Middleware/EnsureUserIsActive.php:13-26` |
| Sign-in | `POST /auth/token {email, password, device_name ≤ 100}` → **201** `{token, token_type: "Bearer", expires_at, user, permissions, modules, settings}`; lifetime `config('erp.app.token_days')` (env `ERP_APP_TOKEN_DAYS`, default 90, minimum 1); email lower-cased | `AuthController.php:48-66` |
| Throttles | 5 failed attempts per email + IP → 422 `email` "Too many attempts. Try again in :seconds seconds." (60 s window); route throttle 10/min on the four public auth endpoints → **429** `{message}` with `Retry-After` | `AuthController.php:104-117`; `routes/api.php:31-36`; `bootstrap/app.php:51-58` |
| Devices | `GET /me/devices` (non-expired tokens), `DELETE /me/devices/{id}` (own only, else 404), `POST /auth/logout` ends only the current token and its push registration | `AuthController.php:69-99`, `:123-144` |
| Password policy | minimum **10 characters with letters and numbers**, confirmed (`password_confirmation`). `PUT /me/password` requires `current_password`, then signs out every **other** token and its push devices. A reset signs out **all** tokens and push devices and marks the email verified | `AuthController.php:173-193`, `:204-233` |
| Invitations / activation | new accounts get a random unusable password and a link `APP_URL/reset-password/{token}?email={email}&invite=1` from password broker `invites` (`expire` = env `ERP_INVITE_EXPIRE_MINUTES`, default 10080 = 7 days; a new link invalidates the previous one). Emailed only when mail is on; the create response `meta` always carries `{invite_url, invite_sent}`. `POST /auth/reset-password {token, email, password, password_confirmation}` uses broker `invites` while the account has never signed in, else the ordinary `users` broker (60 min). `POST /auth/forgot-password` always answers "If the email exists, a reset link has been sent." Activation and reset happen on the **web page** | `UserHooks.php:37-76`; `config/auth.php:106-111`; `AuthController.php:195-233` |
| Invitation admin | `GET /admin/invitations` and `POST /admin/users/{id}/invite` need users `edit` = `all`; Super Admins hidden from / protected against non-supers (403); 422 `account`: "This account is suspended." / "This person has already signed in. They can use "Forgot password" on the sign-in page."; audited as `invite` | `SystemController.php:289-325` |
| User record rules | `email`: "This email is already used by another account." (case-insensitive, **including soft-deleted users**); `role`: "Only a Super Admin can grant the Super Admin role."; `role`: "You cannot change your own role or status."; nobody deletes their own account (§4.8) | `UserHooks.php:20-34` |
| Employee ↔ account automation | `PUT /admin/employees/{id}/account {role}` and `account_role` on `POST/PATCH /records/employees` (one transaction; role errors re-keyed to `account_role`; `meta` = `{invite_url?, invite_sent?, linked?, restored?, account_role}`): existing account → role change only (users edit = `all`); no account → users create = `all`, employee needs an email → `email`: "An email is needed to create the account."; an account with that email already exists → linked / restored unless it belongs to another current employee → `email`: "This email belongs to the account of :name."; missing rights → 403 "You do not have permission to change this record." | `app/Erp/EmployeeAccounts.php:30-88`; `RecordController.php:52-103` |
| Preferences | `PATCH /me/preferences`: `locale` (`ar\|en`), `theme` (`light\|dark\|system`), `preferences.{homeCollection (projects\|tasks\|approvals), sidebarCollapsed, reducedMotion, notificationBadge, emailAlerts, emailDigest}`; merged into the stored JSON; returns the full sign-in payload | `AuthController.php:151-171` |
| First admin | `php artisan erp:install` seeds the matrix and creates the first Super Admin | `routes/console.php:19-49` |

### 6.10 Record codes

`{catalog prefix}-{5-digit zero-padded number}` (e.g. `CLI-00001`); one counter per entity type in
`sequences(type, next)`, incremented under `SELECT … FOR UPDATE` in its own transaction — gap-tolerant (a
rolled-back save still consumes a number). Assigned only on create, unique per table, never sent by the client
(`app/Erp/Sequence.php:10-29`; `RecordService.php:95`). Audit codes use a different scheme (§8). Prefixes are in
the catalog (`TSK`, `TMS`, `LED`, `OPP`, `DSN`, `VID`, `LVE`, `EXP`, `PYR`, `ATT`, `NTF`, …). **[V]**

### 6.11 Soft delete

Every entity model and `users` use `SoftDeletes` (`app/Models/Erp/ErpRecord.php:13`; `app/Models/User.php:25`).
Reference protection is §4.8 rule 5 plus `restrictOnDelete` foreign keys. Consequences outside `RecordService`:
user email uniqueness counts soft-deleted accounts; a deleted account with an employee's email is **restored**
rather than duplicated (`EmployeeAccounts.php:51`, `:66-70`); `ref` validation refuses soft-deleted targets
(`RecordValidator.php:106`); attendance adjustments are soft-deleted on undo. No API restores a deleted record. **[V]**

### 6.12 Attachments, document lines, bookmarks

| Topic | Rule | Source |
|---|---|---|
| Upload | `POST /attachments` (multipart `file`; max = setting `attachment_max_kb`; extension checked against content) returns an **unlinked** attachment; throttle 30/min | `AttachmentController.php:24-38`; `routes/api.php:130` |
| Linking | the record save puts the id (`file` field) or the full id array (`files` field) in the field — §4.6 | `RecordService.php:302-373` |
| Download | `GET /api/v1/attachments/{id}` or the web route `/attachments/{id}`; a linked file needs view access to its record, an unlinked one only its uploader (404). `toApi()` = `{id, name, size, mime, url, image, kind (image\|audio\|video\|file), created_at}`; **`url` points at the web route** | `AttachmentController.php:57-67`; `app/Models/Attachment.php:29-48` |
| Google Drive | optional company-wide storage; a Drive failure is HTTP **503** `{message}`; invisible to the client otherwise | `bootstrap/app.php:46-49` |
| Document lines | the client sends the whole `items` array; the server deletes and rewrites all lines and computes totals (§6.5); `toApi()` returns only `{name, qty, price}` | `RecordService.php:320-343`; `app/Models/DocumentLine.php:19-22` |
| Bookmarks | `POST /bookmarks/toggle {type, id}` → `{saved}`; requires view access to the record | `WorkspaceController.php:55-65` |

---

## 7. Notifications

### 7.1 In-app notifications (`app/Erp/Notifier.php`) **[V]**

A row in `user_notifications` (catalog entity `notifications`): `code` (NTF-…), `name` = title cut to 160 chars,
`status 0`, `owner_id` = employee, `user_id` = account, `priority`, `date` = today, `target_type`, `target_id`,
`created_by` = acting user (`:94-110`). The presenter adds `target_type`, `target_id`, `read_at`.

| Rule | Detail | Source |
|---|---|---|
| No self-notification | `Notifier::user` skips the acting user (`Auth::id()`); scheduler-created ones have no actor | `:51-57` |
| Employee target | every **active** account linked to the employee; if there is none, a row with `user_id = null` is still written (no push, no email) and becomes visible once an account is linked | `:35-49`; `Permissions.php:158-162` |
| Language | a title built by a closure is rendered in the **recipient's** locale; a plain string keeps the actor's language | `:59-75` |
| Bulk imports | `Notifier::quietly` mutes creation; one summary is sent afterwards | `:21-29` |
| Reading | `GET /records/notifications` (own rows); only `status` may be changed (`PATCH` with `lock_version`); `POST /notifications/read-all` → 204, sets `status = 1`, `read_at`, `lock_version + 1` on all unread own rows; unread badge = `GET /counts` | `RecordService.php:53-56`; `RecordController.php:245-254`; `WorkspaceController.php:151-159` |
| Lifetime | a notification never blocks deleting its subject (§4.8 rule 5) — the app must tolerate a `target_id` that no longer resolves (404) **[R]** | `RecordService.php:402-404` |

Every event that creates a notification:

| # | Event | Recipient(s) | Title | `target_type` / `target_id` | Priority | Email kind | Source |
|---|---|---|---|---|---|---|---|
| 1 | Task / escalation / design / video request created with an owner, or owner changed | the new owner (employee) | "Assigned to you · {name}" (recipient's language) | entity type / record id | record `priority ?? 1` | `assigned` | `AssignmentHooks.php:13-25` |
| 2 | Ticket / incident created with an owner, or owner changed | the new owner | "Assigned to you · {name}" (actor's language) | `tickets` or `incidents` / id | `priority ?? 1` | `assigned` | `TicketHooks.php:29-41` |
| 3 | A record enters its pending-approval stage (create, edit or transition) | up to 50 **active** users whose role has `approve` on the entity's module in `role_permissions`, or role `super`; when the entity is `restricted`, only those roles. No four-eyes filter | "Approval needed · {name}" | type / id | 2 | `approval` | `RecordService.php:375-382`; `Notifier.php:78-92` |
| 4 | Decision (approve / reject) | the creator's account, then the `employee` and the `owner` of the record — each person once | "Approved · {name}" / "Rejected · {name}" | type / id | 1 | `decision` (+ `approved`, `note`) | `RecordService.php:490-504` |
| 5 | Comment added | the record's owner, unless the commenter is the owner | "New comment · {name}" | type / id | 1 | — | `RecordService.php:517-519` |
| 6 | Attendance points changed / undone | the employee | "Attendance points: {change} ({date}). Reason: {reason}" / "Attendance points: a change on {date} was undone." | `attendance` / that day's attendance record id **or null** | 2 | — | `DisciplineController.php:129-131`, `:150`, `:184-188` |
| 7 | Overdue reminder (daily 08:30) | the owner | "Overdue · {name}" | `tasks`, `tickets`, `activities`, `milestones` / id | 2 | — | `routes/console.php:57-77` |
| 8 | Spreadsheet import finished | each owner of created rows (one summary) | "{count} imported and assigned to you · {entity}" | type / first created id | 1 | — | `app/Erp/Import/RecordImport.php:474-483` |
| 9 | Jira import finished | each owner (one summary) | "{count} Jira tasks were moved to you" | `tasks` / first created id | 1 | — | `app/Erp/Import/JiraImport.php:215-217` |
| 10 | New lead from a Meta lead form (< 6 h old) | the lead owner | "New lead from Meta · {name / phone / email}" | `leads` / id | 2 | `assigned` | `app/Erp/Ads/LeadSync.php:115-117` |
| 11 | AI workflow pauses at an approval node | approvers of `runs` (module `ai`) | "Approval needed · {run name}" | `runs` / id | 2 | `approval` | `app/Erp/Ai/WorkflowRunner.php:124-132` |
| 12 | AI workflow `action` node with `action = notify` | the workflow's owner | "{message} · {run code}" | `runs` / id | 1 | — | `WorkflowRunner.php:187-194` |

Overdue reminder details (`routes/console.php:57-77`): "open" thresholds `tasks < 7`, `tickets < 4`,
`activities < 2`, `milestones < 2`; `owner_id` not null; `due < today`; max 500 rows per type; at most one per
record, owner and calendar day (matched by the localized "Overdue · " prefix). **The `tasks < 7` threshold is stale** — §12.1.

**[R]** Mobile routing: open `target_type` / `target_id` through `GET /records/{target_type}/{target_id}`; handle
`target_id = null` (row 6), a type the user cannot view (403) and a deleted target (404) by showing the
notification text only.

### 7.2 Email alerts (`app/Erp/EmailAlerts.php`, `app/Notifications/WorkAlert.php`) **[V]**

Only kinds `assigned`, `approval`, `decision`; only when mail really leaves the server (`mail.default` is not
`log` / `array`), the notification has a `target_id`, and the recipient has an email, is active, **has signed in
at least once** and has not set `preferences.emailAlerts = false` (`EmailAlerts.php:17-41`). Queued (3 tries),
after commit, skipped if the record was deleted. The button links to the **web** app:
`APP_URL/{module}/{page}?record={type}:{id}` (`Catalog.php:156-171`) — not a mobile deep link.

### 7.3 Daily digest (`app/Erp/Digest.php`) **[V]**

Command `erp:digest`, scheduled 08:00 (`routes/console.php:104-107`). Skipped when mail is off or today (settings
timezone) is a weekend day. Recipients: active users with `last_login_at` and an email who have not set
`preferences.emailDigest = false`, only if they have something to report. Content: overdue and due-today records
the person **owns** that are open (status below `tasks 2, creative 3, videos 3, tickets 4, activities 2,
milestones 2`), max 8 per list, plus up to 8 pending approvals with total counts (`Digest.php:15-73`).

### 7.4 Push pipeline (FCM) (`app/Erp/Push.php`, `app/Jobs/SendPush.php`) **[V]**

| Step | Behaviour | Source |
|---|---|---|
| Enabled | only when the Firebase service-account JSON exists and is readable at `config('services.fcm.credentials')` (env `FCM_CREDENTIALS`, default `storage/app/private/firebase-service-account.json`). Exposed as `push_enabled` in `GET /app/config` and in the register response | `Push.php:17-22`; `AppController.php:44`, `:106` |
| Trigger | every created notification that has a `user_id`, when push is enabled, dispatches `SendPush(notificationId)` **after commit** | `Notifier.php:111-114` |
| Job | 3 tries, backoff 30 s then 120 s; re-reads the notification and sends **nothing** if it is gone, has no user, or is **already read** | `SendPush.php:15-28` |
| Payload | FCM HTTP v1 `messages:send`, one message per device: `notification.title` = `config('app.name')`, `notification.body` = the notification title text, **`data = {notification_id, type, id}`** where `type` = `target_type` and `id` = `target_id` (all strings, nulls dropped), `android.priority = high` with default sound, `apns` default sound | `SendPush.php:29-33`; `Push.php:44-51` |
| Dead tokens | a device that answers 404 / `UNREGISTERED` is deleted; other failures are reported | `Push.php:57-62` |
| Auth to FCM | self-signed RS256 JWT, scope `firebase.messaging`, access token cached 3300 s | `Push.php:80-103` |
| Device registration | `POST /me/push-devices {token ≤ 512, platform android\|ios\|web, app_version ≤ 32}` → 201 `{push_enabled}`; upsert by token (a token moves to the account that registered it last) and records the Sanctum token id; throttle 30/min. `DELETE /me/push-devices {token}` → 204 | `AppController.php:88-116`; `routes/api.php:51-52` |
| Automatic cleanup | logout, device revocation, password change (other devices) and password reset (all) delete the related push devices | `AuthController.php:94`, `:132`, `:186-189`, `:219-220` |
| Queue | default connection `database`; jobs opt in to `afterCommit`. **Without a running queue worker nothing is pushed or emailed**; in-app notifications are written synchronously regardless | `config/queue.php:16` **[V docs / I effect]** |

### 7.5 User preferences that affect notifications **[V]**

| Preference | Effect | Enforced by |
|---|---|---|
| `locale` (`ar` / `en`) | language of closure-built notification titles, emails | server (`Notifier.php:63-75`) |
| `preferences.emailAlerts` = false | no `assigned` / `approval` / `decision` emails; the in-app notification is still created | server |
| `preferences.emailDigest` = false | no morning digest | server |
| `preferences.notificationBadge` | **client-only**: the web top bar hides the badge (`resources/js/components/layout/topbar.tsx:63`); the server only stores it | client |
| Push on / off | there is **no** server-side push preference; opting out = `DELETE /me/push-devices` | client **[R]** |

---

## 8. Audit (`app/Erp/Audit.php`)

| Aspect | Behaviour | Source |
|---|---|---|
| Row | table `audit_logs`: `code` = `AUD-` + `ymdHisv` + 4 random upper-case chars (not from `sequences`), `name` = `"{action} · {title}"`, `status 0`, `actor` = `"{user name} · {role key}"` or `"system"`, `action`, `module`, `record` (record id), `timestamp`, `result`, `user_id`, `ip`, `user_agent` (≤ 250 chars), `changes` (JSON or null) | `:19-46` |
| Attribution | the explicit `user` argument, else `Auth::user()`; in console runs `ip` and `user_agent` are null | `:28-29` |
| Diff | per attribute `{from, to}`, skipping `password, remember_token, updated_at, lock_version, updated_by` | `:17`, `:49-63` |
| Redaction | for entities with `restricted` (payroll) every value becomes `{redacted: true}` (field names are kept) | `:65-75` |
| Read-only exposure | catalog entity `audit` is `readonly` → every action except `view` / `export` is denied for everyone, Super Admin included (§1.2 rule 2); list through `GET /records/audit` (module `admin` → Super Admin and CEO by default); presenter adds `changes` and `ip` | `Permissions.php:125-127`; `RecordPresenter.php:213` |
| Per-record activity | every record-detail payload carries its **last 20** entries as `activity[] {id, action, actor, at, changes}`; `actor` is re-labelled "Name · Role label" in the request language. It is returned to anyone who can view the record | `RecordService.php:552-563`, `:602-616` |
| Exclusions | audit is excluded from global search and from the mobile catalog for non-admins | `WorkspaceController.php:166`; `AppController.php:65`, `:76` |

Audited events (action → module) **[V]**:

| Action | Module | Where |
|---|---|---|
| `create`, `update` (with diff) | entity type | `RecordService.php:110-117` |
| `delete` | entity type | `RecordService.php:422` |
| `transition` (`status {from, to}`) | entity type | `RecordService.php:456` |
| `approve`, `reject` (`note`) | entity type | `RecordService.php:488` |
| `comment` | entity type | `RecordService.php:516` |
| `export` (csv) | entity type | `RecordController.php:202` |
| `mark-all-read` | notifications | `RecordController.php:251` |
| `login` (app adds the device name), `logout`, `device-revoke`, `password-change`, `password-reset` | auth | `AuthController.php:39`, `:58`, `:96`, `:127`, `:190`, `:225` |
| `punch-in`, `punch-out` | attendance | `AttendanceController.php:187` |
| `points-green/red/black/excused/plus/minus`, `points-undo` | hr | `DisciplineController.php:126`, `:147` |
| `leave-deducted`, `leave-returned` | employees | `LeaveHooks.php:196` |
| `restore` (account), `invite` | users | `EmployeeAccounts.php:68`; `SystemController.php:322` |
| `permission`, `settings` (diff), `export` (workspace), `backup`, `backup-download` | admin | `SystemController.php:55`, `:145`, `:177`, `:339`, `:348` |
| `import`, `import-stage` | entity type | `RecordImport.php:199`, `:391`; `JiraImport.php:218` |
| `reply`, `note` | conversations | `InboxController.php:117` |
| `graph`, `run` | flows | `WorkflowController.php:38`; `WorkflowRunner.php:54` |
| `budget`, `activate`, `pause`, `create`, `delete`, `connect`, `disconnect` | campaigns | `CampaignControl.php:95,118,339,351,590`; `AdConnectController.php:67`; `AdsController.php:605` |

Not audited **[V by absence]**: attachment upload / download, bookmark toggles, preference changes, push-device
registration, inbound webhook messages, Meta lead-sync inserts, invoice status / paid changes made by the balance sync.

---

## 9. Settings (`app/Models/Setting.php`)

Stored as JSON in `settings(key, value)`; only keys present in `DEFAULTS` are read or written; cached forever under
`erp.settings`, flushed on store (`Setting.php:11-76`). **[V]**

**Who can change them:** `PUT /admin/settings` — Super Admin or a role with `admin`/`edit` (default: CEO only), else
403; audited as `settings` with a diff (`SystemController.php:65-68`, `:143-147`, `:353-356`). `currency` has no
validation rule in that endpoint, so it cannot be changed through the API.

**Do they reach clients:** **every key below is returned to every signed-in account** — the `settings` key of
`POST /auth/login`, `POST /auth/token` and `GET /me` is `Setting::values()` unfiltered (`AuthController.php:259`),
and `GET /admin/settings` has **no permission check at all**: it returns `{data: Setting::values(), editable}`
to any authenticated, active account (`SystemController.php:60-63`; route `routes/api.php:116` inside the
`auth:sanctum` group only). The last column lists the *additional*, deliberately filtered exposures.

| Key | Default | Validation (`SystemController.php:69-108`) | Meaning / used by | Also exposed through |
|---|---|---|---|---|
| `company_name` | `FindoGroup` | string ≤ 120 | branding, Drive root folder name | public `GET /app/config` → `company` |
| `currency` | `EGP` | **not editable** | display currency | public `/app/config` → `currency` |
| `timezone` | `Africa/Cairo` | valid timezone | attendance, points, digest | public `/app/config`; `/attendance/today` |
| `shift_start` | `09:00` | `H:i` | attendance | `/attendance/today`; points `rules` |
| `late_grace_minutes` | 15 | integer 0…120 | late threshold | as `late_after` in `/attendance/today` |
| `attendance_networks` | `''` | IPs / CIDR ranges, ≤ 500 chars, normalised to `a, b` | office-network check | only as `network_ok` (bool / null) in `/attendance/today` |
| `checkin_cutoff` | `''` | `H:i` or empty; must be after shift start + grace, else 422 `checkin_cutoff` "The check-in cut-off must be after the shift start and grace period." | self check-in cut-off, absence threshold | `/attendance/today` → `cutoff` |
| `office_location` | `''` | coordinates or a Google Maps link; stored as `lat, lng` | GPS geofence centre | **never** by the attendance endpoints (only the radius) |
| `office_radius_m` | 150 | integer 20…5000 | geofence radius | `/attendance/today` → `geofence.radius` |
| `work_hours_per_day` | 8 | 1…24 | day-wage fallback | points `rules.hours_per_day` |
| `points_enabled` | false | boolean | attendance points, payroll figures | `/attendance/today`; points `rules` |
| `late_penalty` | 0 | 0…100 000 | per late day | points `rules` |
| `absence_penalty_mode` | `day` | `day` or `fixed` | absence penalty basis | points `rules.absence_mode` |
| `absence_penalty` | 0 | 0…1 000 000 | fixed absence penalty | points `rules` |
| `penalty_cap_days` | 5 | integer 0…31 | cap = N × a day's pay | points `rules.cap_days` |
| `reward_target` | 0 (= every working day) | integer 0…31 | green points needed | points `rules` |
| `reward_amount` | 0 | 0…1 000 000 | discipline reward | points `rules` |
| `reward_clean_only` | true | boolean | reward only with no red / black day | points `rules` |
| `points_from` | `''` | `Y-m-d` or empty; auto-set to today when points are switched on | first scored day | points `rules.from` |
| `record_scoping` | true | boolean | §1.3 narrowing, §4.2 `filesForSelf` | — |
| `attachment_max_kb` | 10240 in `DEFAULTS` (migration `2026_11_23_000100_…php:23-25` raises an untouched default to 204800) | integer 256…512 000 | upload size limit | public `/app/config` → `attachment_max_kb` |
| `session_timeout_minutes` | 120 | integer 15…1440 | **web** session lifetime only | — |
| `app_min_version` | `''` | `^\d+(\.\d+){0,3}$` or empty | forced update | public `/app/config` → `app.min_version`, `app.update_required` |
| `app_latest_version` | `''` | same | optional update | public `/app/config` → `app.latest_version` |
| `app_android_url` | `''` | `https://` URL or empty | store link | public `/app/config` → `app.android_url` |
| `app_ios_url` | `''` | `https://` URL or empty | store link | public `/app/config` → `app.ios_url` |
| `ads_lead_owner` | `''` | existing employee id or empty | owner of Meta lead-form leads | — |

`update_required` = `version_compare(X-App-Version, app_min_version, '<')`, false when either is empty
(`AppController.php:49`). **[V]**

**Finding [V facts / I risk]:** the unfiltered `settings` payload discloses `office_location` (exact office
coordinates) and `attendance_networks` (office IP ranges) to every account, although `/attendance/today`
deliberately returns only the radius and a boolean. It also discloses penalty and reward amounts to roles that
otherwise do not see money (§6.3). **[R]** Raise with the backend owner (filter the sign-in payload; add a
permission check to `GET /admin/settings`). Until then the mobile app must not persist, display or log
`settings.office_location` or `settings.attendance_networks`, and should read the values it needs from
`/app/config`, `/attendance/today` and the points `rules` payload instead.

---

## 10. MUST STAY SERVER-CONTROLLED

The mobile app sends intent and displays results. It must never compute, pre-fill as truth, or cache-and-apply any
of the following. **[V]** for each source; the third column is **[R]**.

| # | Computation / decision | Source | What the app does instead |
|---|---|---|---|
| 1 | Record codes (`{PREFIX}-00000`) | `app/Erp/Sequence.php:10-29` | never send `code`; display the one in the response |
| 2 | `lock_version` increments and conflict detection | `RecordService.php:80-85`, `:93`; `InvoiceBalance.php:56-59`; `LeaveHooks.php:193` | send the last value read; replace the local copy after every response; on 409 reload and show the message |
| 3 | Attendance time, lateness and status | `AttendanceController.php:140-142`, `:162`, `:256-259` | call `POST /attendance/punch` with no time; display `record` and `server_time` |
| 4 | Check-in cut-off, office-network and geofence decisions, distance | `AttendanceController.php:143-148`, `:274-300`; `Discipline.php:156-163` | send `lat` / `lng` / `accuracy` only; show the 422 message on field `action` |
| 5 | Which shift a check-out closes (overnight logic, 14 h limit) | `AttendanceController.php:229-248`; `AttendanceHooks.php:16`, `:45-55` | send `action: "out"`; display the returned record |
| 6 | Idempotent replay of punches and inbox replies | `AttendanceController.php:128-136`; `InboxController.php:81-93` | generate one `Idempotency-Key` per user tap and reuse it on retry; trust the replayed body |
| 7 | Leave working days (`days`); weekend and holiday calendar | `LeaveHooks.php:38-53`, `:115` | show `data.days` after saving; do not preview a day count locally (holidays are not exposed) |
| 8 | Leave overlap, casual caps, balance sufficiency | `LeaveHooks.php:72-106` | submit and show the 422 on `date` / `end` / `category` |
| 9 | Leave balance deduction and return, `deducted` | `LeaveHooks.php:119-200` | never adjust a displayed balance locally; re-read it |
| 10 | Attendance day colours, points, targets, penalties, cap, reward and reward status | `Discipline.php:213-350` | render `GET /attendance/points/{employee}` as returned |
| 11 | A day's pay used for penalties | `Discipline.php:359-379`; `PayrollHooks.php:83` | display `money.day_wage` when present |
| 12 | Payroll `attendance_penalty` / `attendance_reward`, their freeze at approval, period uniqueness, the gross check | `PayrollHooks.php:27-87` | display the stored fields; show the 422 |
| 13 | Who may see salary amounts (payroll scope, points amounts, audit redaction) | `Permissions.php:131-135`; `DisciplineController.php:200-203`; `Audit.php:68-72` | show money only when the payload contains it; never infer hidden amounts |
| 14 | Invoice `total`, `paid`, `outstanding` and Issued / Partially paid / Paid status | `RecordService.php:320-343`; `InvoiceBalance.php:23-60`; `RecordPresenter.php:189-193` | display server values; offer only Draft / Issued as editable status |
| 15 | Payment acceptance (issued invoice, remaining balance under row lock) | `PaymentHooks.php:42-60` | submit and show the 422 on `invoice` / `amount` |
| 16 | Revenue-recognition flag on drafts | `InvoiceHooks.php:38-40` | display the returned `recognized` |
| 17 | Document line totals and proposal totals | `RecordService.php:326-341` | a live preview while typing is fine, but the saved `total` from the response is the truth |
| 18 | Deal probability | `DealHooks.php:11-39` | display the returned `probability` after a stage change |
| 19 | Proposal version history and the automatic return to Pending | `ProposalHooks.php:18-73` | re-render status and `versions` from the response |
| 20 | Ticket / incident resolution date (`end`) | `TicketHooks.php:16-27`, `:43-52` | do not set `end` when resolving; display the returned value |
| 21 | Allowed stage transitions, what counts as a decision, who may decide (four-eyes, requester-approves) | `RecordService.php:167-224`, `:565-599` | render `abilities.{edit, delete, approve, transitions, comment}` from the detail payload; never derive them from the catalog |
| 22 | Frozen (approved) records and who may reopen | `RecordService.php:226-255`, `:397-399` | follow `abilities`; show the 422 / 409 |
| 23 | Self-service employee forcing | `RecordService.php:57-62`; `Permissions.php:221-225` | hide or lock the `employee` field for own-mode users; display the returned value |
| 24 | Record scoping / visibility | `Permissions.php:152-259` | lists are already narrowed; never filter client-side as a security measure; treat 404 as "not visible" |
| 25 | Budget-increase threshold, the request it creates, current budget (`amount`) | `CampaignControl.php:78-82`; `BudgetChangeHooks.php:32-38` | handle the 202 `{applied: false, request}` answer |
| 26 | Notification creation, recipients, language, `read_at` | `Notifier.php`; `NotificationHooks.php:10-13` | only flip `status` (or call read-all) |
| 27 | Push payload and dead-device pruning | `SendPush.php:22-34`; `Push.php:44-62` | register / forget the FCM token; route by `data.type` / `data.id` |
| 28 | Audit trail (actor, IP, user agent, diff) | `Audit.php:19-46` | display `activity`; never write audit data |
| 29 | Invitation / reset tokens, password policy, token expiry, forced sign-out of other devices | `UserHooks.php:60-76`; `AuthController.php:56`, `:173-233` | mirror the policy text only as a hint; handle 401 by returning to sign-in |
| 30 | Email uniqueness and role-escalation guards for accounts | `UserHooks.php:18-35`; `EmployeeAccounts.php:30-81` | show the 422 |
| 31 | Lead email uniqueness; ownership of Meta leads | `LeadHooks.php:16-29`; `LeadSync.php:122-137` | show the 422 |
| 32 | Attachment linkage, per-file permission, removal of dropped files; `kind` detection | `RecordService.php:302-373`; `AttachmentController.php:57-67`; `Attachment.php:39-45` | upload, then send the **full** id list; display `kind` from the payload |
| 33 | Forced-update decision (`app.update_required`) | `AppController.php:49` | send `X-App-Version`; obey the flag |
| 34 | Dashboard KPIs, costing, aging, capacity, approvals counts | `Metrics.php`; `InsightController.php:45-67`; `Approvals.php:30-72` | display endpoint results; never recompute from lists |
| 35 | Warnings on a record (allocation > 100 %, lead without contact) | `RecordService.php:591` | display `warnings[]` |
| 36 | Deep-link paths in emails | `Catalog.php:156-171` | route by `target_type` / `target_id` |
| 37 | Effective permissions and sidebar modules | `Permissions.php:276-290`; `AuthController.php:253-258` | use `permissions` and `modules` from the server; never ship the default matrix in the app |
| 38 | Late threshold, cut-off, geofence radius | `Discipline.php:75-81`, `:114-122` | display `late_after`, `cutoff`, `geofence.radius` from `/attendance/today` |

---

## 11. Client-side duplication to avoid

| # | Duplicated logic | Where it lives today | Risk | Recommendation |
|---|---|---|---|---|
| 1 | **Net pay** = `base + allowances + attendance_reward − deductions − attendance_penalty` | **only** in the web client: `resources/js/components/records/record-sheet.tsx:306` **[V]**. The server neither computes nor stores it (§6.4) | a second client inventing or rounding it differently shows a different salary | **Backend gap [R]:** add a server-computed `net` to the payroll presenter. Until then the mobile app either omits "Net pay" or uses exactly this formula, labelled as derived, in one place |
| 2 | Invoice / proposal totals while editing lines | server (`RecordService.php:320-343`); the web form previews | rounding drift | preview with `round(qty × price, 2)` per line, then trust the response **[R]** |
| 3 | Stage lists, transitions, required fields | catalog (served by `GET /catalog`) | hard-coded copies go stale (it already happened in the server itself — §12.1) | read from the catalog at run time; cache with the ETag **[R]** |
| 4 | Default permission matrix | `Permissions::defaults()` | the live matrix is editable | never embed it (§10 #37) **[R]** |
| 5 | Password policy (10 chars, letters + numbers) | `AuthController.php:178`, `:209` | drift | show as a hint only; the 422 is authoritative **[R]** |
| 6 | Notification badge visibility | web client only (`topbar.tsx:63`) | none | honour `preferences.notificationBadge` for parity **[R]** |
| 7 | "Open" definitions (task not completed, request not completed) | several server read models, some stale (§12.1) | inconsistent counts between home and lists | filter lists by explicit `status=` values taken from the catalog **[R]** |

---

## 12. Contradictions and gaps between docs, tests and code

### 12.1 Stale stage indexes after "simple work statuses" **[V facts / I effects]**

Migration `2026_11_24_000200_simple_work_statuses.php` reduced tasks to stages 0…2 and design / video requests to
0…3, but these places still use the old 8-stage / 7-stage indexes:

| Where | Stale value | Effect | Impact on mobile |
|---|---|---|---|
| `docs/mobile-api.md:136-138` | "My tasks": `status=0,1,2,3,4,5,6`; stages 0 Backlog … 7 Done | the documented query returns **completed** tasks too; `status > 2` is rejected on write (`RecordValidator.php:70`) | do not follow the doc; open tasks = `status=0,1` |
| `docs/mobile-api.md:140-142` | design / video stages 0 Brief … 6 Delivered; open = `status=0..5` | same | open requests = `status=0,1,2` |
| `routes/console.php:61` | overdue reminders treat tasks as open while `status < 7` | a completed task (2) with a past due date gets a daily "Overdue" notification **and push** | users will receive wrong pushes; cannot be fixed client-side |
| `app/Http/Controllers/Api/DashboardController.php:73` | workspace `attention` lists own tasks with `status != 7` | completed tasks stay in "my priorities" | do not treat that list as "open work" |
| `DashboardController.php:82`; `app/Erp/Metrics.php:227` | open design / video requests = `status < 6` | completed requests (3) counted and listed as open / overdue | same |
| `app/Erp/MyWork.php:14`, `:28` (`DELIVERED = 6`) | open requests = `status != 6` | completed requests appear in a designer's home list (`GET /home?collection=requests`); `tests/Feature/TeamWorkflowTest.php:80` pins the obsolete value | filter client-side by `status < 3` or use the records list |
| `app/Erp/Metrics.php:176` | "Blocked by dependency" = dependency `status != 7` | every task with a dependency counts as blocked | KPI unreliable |
| `app/Erp/Import/JiraImport.php:28-40`, `:164` | Jira statuses mapped to stages 0…7 and written by direct update | imported tasks can hold status 3…7, outside the stage list | the app must render an unknown stage label defensively |

Correct usages for comparison: `WorkspaceController.php:30` (`status != 2`), `Digest.php:15`,
`ProjectManagerDashboard.php:25-26`.

### 12.2 Rules implied by names or docs that have no server logic **[V]**

| Topic | What exists | What does not exist | Impact on mobile |
|---|---|---|---|
| SLA | entity `sla` (policies), page "SLA management", the ticket's `sla` reference and `due` field, a KPI "Overdue open tickets" | nothing derives a due date from a policy, tracks response time or flags a breach on the record. (README and `docs/` do not claim automation — the expectation comes only from the catalog labels) | show `due` as entered; do not build SLA timers |
| Escalation | entity `escalations` with an assignment notification | no automatic escalation of tickets | manual entity only |
| Lead → deal conversion | KPI "Lead-to-deal conversion" (`Metrics.php:208-218`); deals require a `lead` | no endpoint or hook creates a deal, client or contact from a lead | "Convert" would be a plain `POST /records/deals` with `lead` pre-filled; propose a backend action if atomicity is wanted **[R]** |
| Reversing journal entries | README says posted entries "are corrected with a reversing entry, never edited" (`README.md:67-68`); a code comment repeats the policy (`LedgerHooks.php:11-12`) | no reversing-entry feature; an approver can return a posted entry to Pending and edit it (§4.5; pinned by `tests/Feature/CompanyPoliciesTest.php:162-164`) | do not offer "reverse"; follow `abilities` |
| Sprint belongs to the task's project | picker narrowing only | no server check | — |

### 12.3 Documentation contradicts code **[V]**

| # | Doc says | Code / catalog says | Impact on mobile |
|---|---|---|---|
| 1 | `README.md:5`: "12 modules, 99 pages and 67 record types" (`docs/PLAN.md:18`: 67 entities) | catalog: **13 modules, 107 pages, 70 entities** (scripted count) | rely on `GET /catalog` |
| 2 | `README.md:55-57`: record scoping "PMs: their projects" | PMs see every project and task (`Permissions.php:228-232`; no `pm` in `OWN_ROWS`) | PM screens show all projects |
| 3 | `README.md:61-62`: frozen types = leave, timesheets, expenses, payroll, journal entries, budgets | also `budgetChanges` (7 in total) | — |
| 4 | `docs/mobile-api.md:200`: uploads "pdf, images, office files, zip", 10 MB by default | video and audio are allowed too (`AttachmentController.php:24-25`); a migration raises an untouched default to 204 800 KB while `Setting::DEFAULTS` still says 10240 | read the limit from `/app/config.attachment_max_kb`; never hard-code |
| 5 | `README.md:118-119`: scheduler = backup 02:00, reminders 08:30, housekeeping | also digest 08:00, invite cleanup every 6 h, ads sync hourly, Meta leads every 10 min (`routes/console.php:79-107`) | none |
| 6 | `README.md:129`: downloads go through `/api/v1/attachments/{id}` | the `url` in payloads is the **web** route `/attachments/{id}` (`Attachment.php:36`) | build the API URL from the attachment `id` and send the bearer token; do not follow `url` blindly |
| 7 | `README.md:10`: "Sanctum (session cookie)" | also per-device bearer tokens (`AuthController.php:48-66`) | none |
| 8 | `docs/mobile-api.md:22`: `Idempotency-Key` only for the punch | also honoured by `POST /inbox/threads/{id}/messages` | use it for inbox replies |
| 9 | `.env.example` | omits `FCM_CREDENTIALS`, `ERP_APP_TOKEN_DAYS`, `ERP_ADS_BUDGET_LIMIT` and the ad-platform variables that `config/` reads (per the notes) | push may be unconfigured in a given environment — check `push_enabled` |
| 10 | earlier analysis notes: design / video approval reachable through `/transition` | only `/decision` (§4.10) | use `/decision` for approve |

### 12.4 Gaps found while reading the permission and lifecycle code **[V facts / I assessment]**

| # | Observation | Source | Impact on mobile |
|---|---|---|---|
| 1 | `GET /admin/settings` has no permission check; the sign-in payload returns all settings | §9 | privacy: do not store `office_location` / `attendance_networks` |
| 2 | `abilities.edit` / `abilities.delete` can be `true` for an own-mode requester's **rejected** request although the server refuses | §4.12 | show the error; optionally hide Edit / Delete when an own-mode record's status is neither 0 nor pending |
| 3 | "Approval needed" notifications go to every approver-role member (minus the actor) with no four-eyes filter, so the record's subject or owner may be notified and then refused | `Notifier.php:78-92` vs `Approvals.php:50-67` | a pushed approval may open a record with `abilities.approve = false` |
| 4 | An employee without `hr`/`view` cannot read their own `leave_balance` through any endpoint | §6.2 | a "leave balance" widget is not possible today — backend gap **[R]** |
| 5 | Holidays and weekend configuration are not exposed to clients | `config/erp.php:60-65` | no reliable local preview of leave days (the points `rules.weekend` array is the only hint) |
| 6 | `sales_manager` (default matrix) sees **all** timesheets and **all** expenses because it has `projects`/`view` and `finance`/`view`, while its own create / edit / delete are `own` | §3 | list screens for that role mix own and others' rows; use `mine=1` for "my requests" |
| 7 | Files and folders are narrowed only for five roles; CEO, PM, Sales Manager, Account Manager and Media Buyer see everyone's files, including category "Personal" | `Permissions.php:78-85` | confirm intent before building a "Personal files" feature |
| 8 | Picker queries are unscoped when the user cannot view the referenced type | `RecordController.php:153-155` | names of records outside the user's scope may appear in pickers |
| 9 | Ticket assignment titles are in the actor's language, task / design assignment titles in the recipient's | `TicketHooks.php:34` vs `AssignmentHooks.php:18` | cosmetic |
| 10 | Mixed time zones: attendance, points and the digest use the `timezone` setting; ticket resolution dates, overdue reminders, dashboards and notification `date` use `now()` in `APP_TIMEZONE` | `Discipline.php:171-174`; `TicketHooks.php:25`; `routes/console.php:58`; `Notifier.php:106` | consistent only while both are Africa/Cairo |
| 11 | Meta lead-form leads are inserted without an audit entry or the lead email check | `LeadSync.php:99-114` | duplicates possible; none for the app |
| 12 | `runs` use pending index **0** with stage list `release` (0 = "Scheduled") | catalog | label "Scheduled" means "awaiting approval" for a paused run |

### 12.5 Behaviour pinned by tests but absent from the docs **[V]** (test sources, not executed)

- Notifications accept only `status`; other fields are ignored without error (`ApprovalIntegrityTest.php:119-135`).
- A guest without `Accept: application/json` still gets 401 JSON `{message: "Unauthenticated."}` (`AuthTest.php:52-58`).
- Picker narrowing `options?where[<ref field>]=<id>` and `options?status=1,2` (`PrivacyAndPickersTest.php:35-47`).
- Calendar events are private to their creator and owner (`PrivacyAndPickersTest.php:13-33`).
- Night-shift check-out, the forgotten-shift refusal, check-in into an existing empty record (`BusinessFixesTest.php:148-196`).
- Point states `none`, `excused`, `pending`, `future`; `reward_status` values; `plus` / `minus` (`AttendancePointsTest.php`).
- Leave: null type = annual; drafts may overlap; pre-policy approvals return nothing; approval re-checks the balance (`CompanyPoliciesTest.php:40-105`).
- Password change keeps the current device and signs out the others; reset signs out all (`MobileApiTest.php:93-110`).
- Catalog endpoint: entities limited to viewable ones, `ETag` + `If-None-Match` → 304 (`MobileApiTest.php:128-146`).
- Push: dead devices dropped; nothing is sent when Firebase is not configured (`MobileApiTest.php:170-252`).
- Two sign-in throttles: 422 after 5 failures per email + IP, 429 after 10 requests per minute (`AuthTest.php:27-41`; `QaReportFixesTest.php:59-67`).

---

## 13. Unresolved questions **[?]**

| # | Question | Why it matters |
|---|---|---|
| 1 | What is the **live** `role_permissions` matrix in production, and has it diverged from §2.3? | §3 is computed from defaults; real role behaviour may differ |
| 2 | Is `record_scoping` on in production? | decides whether developers / sales / designers see only their rows |
| 3 | Will the backend filter the `settings` payload and protect `GET /admin/settings`? | §9 — office coordinates and IP ranges leak to every account |
| 4 | Will the server expose `net` pay (§11) and the employee's own `leave_balance` (§12.4 #4)? | both are needed for obvious mobile screens |
| 5 | Will the stale stage indexes (§12.1) be fixed — especially the overdue reminder that pushes about completed tasks? | wrong notifications reach phones |
| 6 | Do production tasks hold out-of-range statuses (3…7) from Jira imports? | the app needs a defensive "unknown stage" rendering |
| 7 | Is FCM configured (`push_enabled`) and is a queue worker running in production? | without both, no push is ever delivered |
| 8 | What is the effective `attachment_max_kb` in production (10 MB or 200 MB)? | upload UX and chunking decisions |
| 9 | Is it intended that `abilities.edit` is true on rejected self-service requests (§12.4 #2)? | UI consistency; possible backend fix |
| 10 | Is it intended that approver notifications ignore the four-eyes rule (§12.4 #3)? | noise for CEOs / PMs who own the record |
| 11 | Is it intended that Sales Managers see all timesheets and expenses, and that non-narrow roles see all files (§12.4 #6, #7)? | privacy expectations for mobile lists |
| 12 | Should the mobile app offer in-app activation / password reset, or keep them on the web page as today? | `POST /auth/forgot-password` and `/auth/reset-password` exist, but the links open the web app |
| 13 | Does the test suite pass at this commit? | not executed here; `TeamWorkflowTest.php:80` and `MigrationToolsTest.php:287-302` pin obsolete stage indexes |
| 14 | Are weekend / holiday lists going to be exposed for a leave-days preview? | §12.4 #5 |
| 15 | For design / video requests, who decides when the account manager is also the `owner` (doer)? By code only another `am` approver or a Super Admin can | role coverage in small teams |
