# Catalog Analysis

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. Counts were computed
> by script over `resources/erp/catalog.json` (6 467 lines).
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.

## 1. What the catalog is

`resources/erp/catalog.json` is the single schema of the ERP. Three consumers read the same file:

| Consumer | How | Source |
|---|---|---|
| API | `App\Erp\Catalog` loads the JSON once per process and exposes typed accessors; validation, queries, serialisation, permissions and routing derive from it | `app/Erp/Catalog.php` |
| Database | `php artisan erp:scaffold` generated one migration + model per entity | `app/Console/Commands/ErpScaffold.php` |
| Web client | **bundled at build time**: `import raw from '@erp/catalog.json'` | `resources/js/lib/catalog.ts:1` |
| Mobile app | **served at run time**: `GET /api/v1/catalog`, filtered per account, with an ETag | `app/Http/Controllers/Api/AppController.php:61-85` |

The last row is the important one for this project: the backend already exposes the catalog to a
mobile client, and does so better than the web bundle (permission-filtered, cacheable, updatable
without an app release).

## 2. Top-level structure **[V]**

```jsonc
{
  "version": 1,
  "currency": "EGP",
  "modules":  [ { "key", "label": {ar,en}, "pages": [ { "key", "label", "kind", "requires"? } ] } ],  // 13
  "roles":    [ { "key", "label": {ar,en}, "nav"?: [moduleKey…] } ],                                   // 11
  "stages":   { "<setKey>": [ {ar,en}, … ] },                                                          // 21 sets
  "entities": { "<typeKey>": { …entity definition… } }                                                 // 70
}
```

### 2.1 Verified counts vs. documentation

| | README (`README.md:5`) | Catalog |
|---|---|---|
| Modules | 12 | **13** |
| Pages | 99 | **107** |
| Record types | 67 | **70** |

The README predates the `am` (account management) module, the per-platform marketing pages, and
the `services`, `budgetChanges` and `folders` entities **[I — from dated migrations]**.

## 3. Modules and pages **[V]**

A module is a sidebar section; a page is a route `/{module.key}/{page.key}`. A page has exactly
four possible keys: `key`, `label`, `kind`, and optionally `requires` (7 pages).

- `kind` selects the renderer. It is either an **entity type key** (generic records page), a
  `board:<type>` (kanban over that entity: `board:deals`, `board:tasks`), or a **composite kind**
  with a hand-built screen.
- `requires` names an entity whose `view` permission the page needs in addition to module access
  (the AM dashboard and calendar need `clients`; the five ad-platform pages need `campaigns`)
  (`resources/js/pages/module-page.tsx:76`).

Page kinds and what renders them (`resources/js/pages/module-page.tsx:84-155`,
`resources/js/lib/session.ts:109-116`):

| Kind | Pages | Renderer |
|---|---|---|
| *entity key* (61 distinct kinds, some used by two pages) + `board:deals`, `board:tasks` + `creativeApprovals` | **69** | generic `RecordsPage` (table / board, presets) |
| `dash` | 12 | `DashboardPage` (section chosen by module, or by role on `home/overview`) |
| `inbox` | 6 | `InboxPage` (one per channel filter) |
| `ads` | 5 | `AdsPage` (one per platform) |
| `calendar` | 3 | `CalendarPage` (scope: home / marketing / comms) — entity-backed but custom |
| `costing` | 2 | `CostingPage` |
| `exchange` | 2 | `ExchangePage` (import/export; `backup` variant) |
| `approvals`, `attendance`, `org`, `project`, `portal`, `flow`, `permissions`, `settings` | 1 each (8) | dedicated feature pages |

So **69 of 107 pages are one generic screen with different parameters**, and the remaining 38 are
served by 14 hand-built components. `creativeApprovals` is a generic page with a status preset
(`status=2,3`), mapped through `KIND_TYPE`.

Seven entities have no page of their own: `projects`, `sprints`, `campaigns`, `channels`,
`conversations`, `flows`, `folders` — they appear inside composite screens or pickers.

Full page list: `MODULES_AND_FEATURES.md`.

## 4. Roles **[V]**

`roles[]` holds `key` and `label`; four roles also carry `nav`, a whitelist of sidebar sections:

| Role key | Label | `nav` |
|---|---|---|
| `super` | Super Admin | — |
| `ceo` | CEO | — |
| `pm` | Software Project Manager | — |
| `developer` | Developer | — |
| `qa` | QA Tester | — |
| `sales_manager` | Sales Manager | — |
| `sales` | Sales Executive | — |
| `account` | Account Manager (Social Media) | `home, am, marketing` |
| `designer` | Graphic Designer | `home, am` |
| `motion` | Motion Designer | `home, am` |
| `media_buyer` | Media Buyer | `home, am, marketing` |

`nav` only shapes navigation; data access is still the permission matrix
(`app/Erp/Catalog.php:139-150`). The **permission matrix itself is not in the catalog** — defaults
live in `app/Erp/Permissions.php:30-72` and the live matrix in the `role_permissions` table.

## 5. Stage sets **[V]**

`stages` is a map of ordered label arrays. A set is used two ways:

1. as an entity's **status** workflow — `entity.status` names the set;
2. as an **enum** for a field — `field.enum` names the set.

In both cases the stored value is the **zero-based index**. Reordering or inserting in the middle
of a set is a data migration, which is why the mobile app must never hard-code indexes beyond what
the catalog tells it. The pseudo-set `roles` resolves to role labels (`Catalog.php:93-100`).

All 21 sets with their indexes are listed in `DATA_MODELS.md` §7.

## 6. Entity definition **[V]**

Keys found across the 70 entities (count of entities using each):

| Key | Count | Meaning |
|---|---|---|
| `label` | 70 | `{ar, en}` plural label |
| `table` | 70 | database table |
| `module` | 70 | owning module — **drives permissions** (role × *module* × action) |
| `prefix` | 70 | code prefix (`TSK` → `TSK-00042`) |
| `status` | 70 | stage-set key for the `status` column |
| `fields` | 70 | ordered field list (order = form order) |
| `required` | 70 | keys required on create |
| `columns` | 70 | keys shown as list columns |
| `approval` | 19 | `{pending, approve, reject}` stage indexes |
| `comments` | 16 | comment thread enabled |
| `transitions` | 7 | allowed stage moves: `transitions[from] = [to…]` |
| `lockOnApproval` | 7 | approved records are frozen |
| `printable` | 5 | has a print view (proposals, contracts, invoices, payments, payroll) |
| `selfService` | 3 | anyone may file their own (timesheets, expenses, leave) |
| `requesterApproves` | 2 | the requester, not the doer, approves (creative, videos) |
| `restricted` | 1 | role whitelist (payroll: `super`, `ceo`) |
| `readonly` | 1 | no writes (audit) |

### 6.1 Fields

A field has `key`, `label {ar,en}`, `type`, and for some types `ref`, `enum`, `filterBy`,
`pickStatus`. There are **19 field types** and **392 fields**; the full type table with validation
and wire formats is `DATA_MODELS.md` §3.

- **Relations**: `type: "ref"` + `ref: "<entityKey>"` (128 fields). The column is `<key>_id`; the
  API returns the id and resolves names in a `refs` map.
- **Dependent pickers**: `filterBy` (2 fields) and `pickStatus` (1 field) constrain a picker; see
  `DATA_MODELS.md` §9.
- **Implicit fields**: `name` and `status` are not in `fields` — every entity has them.

### 6.2 Required fields and validation

`RecordValidator::rules()` builds Laravel rules from the catalog (`app/Erp/RecordValidator.php:64-101`):

- `name`: required on create, ≤ 160 chars.
- `status`: optional, integer within the stage set.
- `lock_version`: **prohibited on create, required on update**.
- each field: `required` if listed in `entity.required` (on update: "sometimes, required" — may be
  omitted, may not be emptied), otherwise optional and nullable, plus the type rules.

Anything beyond type and presence — balances, uniqueness, overlaps, consistency between records —
is **not in the catalog**. It lives in per-entity hook classes (`app/Erp/Hooks/*`) and surfaces to
clients only as 422 errors. See `PERMISSIONS_AND_BUSINESS_RULES.md`.

### 6.3 Workflow transitions

`transitions` is an adjacency list indexed by current status. Example — `tickets`:
`0→[1] · 1→[0,2] · 2→[1,3,4] · 3→[2,4] · 4→[2,5] · 5→[0]`.

- Entities **with** `transitions` (7: `tasks`, `leads`, `deals`, `changes`, `tickets`, `creative`,
  `videos`): new records must start at 0; moves go through
  `POST /records/{type}/{id}/transition`; other moves are 422.
- Entities **without** `transitions` (63): `status` may be set freely through create/`PATCH`,
  except approval decisions (below). `POST …/transition` answers **404** for them
  (`RecordService.php:433-435`).

### 6.4 Approval states

`approval: {pending, approve, reject}` marks three stage indexes. 15 of the 19 approval entities
use the `approval` stage set (0 Draft · 1 Pending · 2 Approved · 3 Rejected); the exceptions are
`changes` (pending 2 / approve 3 / reject 1), `creative` and `videos` (pending 2 / approve 3 /
reject 1) and `runs` (pending 0 / approve 2 / reject 3).

Semantics enforced by `RecordService` (not by the catalog): moving into approve/reject is a
*decision* that only `POST …/decision` may perform, under the four-eyes rule; `lockOnApproval`
freezes the record afterwards; `requesterApproves` swaps who is excluded from deciding.

## 7. Translations **[V]**

Three separate stores — the mobile app needs to treat them differently:

| Store | Content | Used by |
|---|---|---|
| Catalog labels `{ar, en}` | module, page, role, stage, entity and field names | both clients — **data, delivered by the API** |
| `resources/js/lib/strings.ts` | UI chrome of the web client (buttons, empty states, hints) | web only — **the mobile app needs its own equivalent** |
| `lang/ar.json`, `lang/ar/*.php` | server messages: validation errors, notifications, emails (English is the key) | API responses, selected by `X-Locale` |

Consequences: validation and business-rule messages arrive **already translated** from the server;
the app must display `message` / `errors[field][0]` verbatim and never re-word them.

## 8. How the web client consumes the catalog **[V]**

`resources/js/lib/catalog.ts` exposes `entity()`, `field()`, `stage()`, `statusStages()`,
`pageFor()`, `findPage()`, `listFields()`, and two things that are **presentation knowledge held
outside the catalog**:

- `tones` (`catalog.ts:139-157`): stage-set → colour tone per index
  (`ok | warn | bad | info | violet | gray | ember`);
- `explicitPage` (`catalog.ts:99-111`): the canonical page for opening a record of a type.

Rendering chain: `router.tsx` → `/{module}/{page}` → `ModulePage` switches on `page.kind` →
`RecordsPage` (list/board) → `RecordSheet` (detail) → `RecordForm` (create/edit), each driven by
`entity.fields`, `columns`, `required`, `transitions`, `approval` and the per-record `abilities`
returned by the API. The field-type → widget mapping is in `MOBILE_FEATURE_MAPPING.md`.

## 9. What the mobile app gets from `GET /catalog` **[V]**

```jsonc
{ "version", "currency", "roles", "stages",
  "modules":  [ …only sections this account may open… ],
  "entities": { …only types with view access… },
  "permissions": { "<type>": { "view": "all"|"own", … } } }
```

- Response headers: `ETag: "<md5 of payload>"`, `Cache-Control: private, no-cache`.
- `If-None-Match: <etag>` → **304** with no body.
- The payload differs **per account** (role, permission matrix). A catalog cached for one user must
  never be shown to another.
- A change to the permission matrix or to `catalog.json` changes the ETag, so the app picks it up
  on the next launch without a release.

## 10. Reuse assessment for Flutter

### 10.1 Reuse as-is **[R]**

| Catalog part | Mobile use |
|---|---|
| `modules[].pages[]` + `kind` | navigation tree and screen dispatch |
| `entities[].fields` | dynamic forms and detail sections |
| `entities[].columns` | which fields appear on list cards |
| `entities[].required` | required markers and pre-submit hints |
| `stages` | status chips, enum pickers |
| `transitions`, `approval` | which actions *can* exist; the per-record `abilities` decide which *do* |
| `labels {ar,en}` | all schema-level text in both languages |
| `permissions` | hide create/edit/delete/approve/export entry points |
| `comments`, `selfService`, `lockOnApproval`, `printable`, `readonly` | feature flags per type |

### 10.2 Needs a mobile-specific implementation **[R]**

| Need | Why the catalog is not enough |
|---|---|
| Card layout per entity | `columns` is a flat list tuned for a desktop table; a phone card needs title / subtitle / trailing roles. Derive a default (first 2–3 columns + status chip) and allow overrides for high-traffic types. |
| Stage tone colours | `tones` lives in web code, not in the catalog. |
| Composite screens (14 kinds) | dashboards, inbox, attendance, calendar, approvals, etc. have no schema. |
| Field grouping in long forms | `fields` is a flat ordered list; there is no section metadata. |
| Icons per module/page | held in `resources/js/lib/icons.ts`, not in the catalog. |
| UI strings | `strings.ts` is web-only. |
| Mobile suitability of each page | no flag exists; `MOBILE_FEATURE_MAPPING.md` proposes one. |

### 10.3 API vs. generated local copy — decision

**Recommendation: consume the catalog from `GET /catalog` at run time; do not generate a versioned
local copy as the source of truth.** **[R]**

| Option | Pros | Cons |
|---|---|---|
| **A. Run-time `GET /catalog` (recommended)** | Already built, permission-filtered, ETag-cached; schema and permission changes reach phones without a store release; one source of truth; no duplicated rules | First launch needs the network; the app must tolerate unknown kinds/field types |
| B. Generated Dart from `catalog.json` at build time | Compile-time types; works on first launch offline | Every catalog change forces an app release; permission filtering must be re-implemented client-side; drifts from the server — exactly the duplication the brief forbids |
| C. Hybrid: run-time catalog + a small **mobile presentation map** bundled in the app | Keeps A's benefits; lets the app carry card layouts, icons, tones and "mobile suitability" per kind | A second, small file to maintain — but it holds *presentation only*, never rules |

Adopt **C**: the server catalog is authoritative for structure and rules; the app ships a
presentation overlay keyed by entity/page kind, with safe defaults for keys it does not know.
Persist the last good catalog (keyed by user id + ETag) so the app starts offline in read-only
mode.

### 10.4 Rules the app must follow **[R]**

1. Never encode a business rule that the server already enforces. Client-side checks are limited
   to what the catalog states (required, type, max length, numeric range) and exist only to save a
   round trip — the server's 422 is always the final word.
2. Never hard-code stage indexes except where a documented workflow requires it (e.g. submitting a
   leave request = `status: 1`, read from `entity.approval.pending`, not from a literal).
3. Treat unknown `kind`, field `type`, entity flags and extra response keys as forward-compatible:
   fall back to a generic renderer or hide the page, never crash.
4. Gate every action on the record's `abilities`, not on the catalog alone.

## 11. Gaps and risks

| # | Finding | Impact |
|---|---|---|
| C1 | `catalog.version` is `1` and is not bumped on change; the ETag is the only change signal. | Use the ETag, not `version`, for cache invalidation. |
| C2 | `tones`, icons and `explicitPage` are client-side knowledge. | Must be re-created in the app's presentation overlay; could later be moved into the catalog (backend change, optional). |
| C3 | The web TypeScript `Entity` type does not declare `requesterApproves` (added in the latest commit). | Harmless on web; shows the catalog evolves faster than typed clients — reinforces §10.4-3. |
| C4 | No per-field metadata for help text, placeholder, grouping, read-only or conditional visibility. | Long forms need an app-side grouping heuristic. |
| C5 | Docs lag the catalog: `docs/mobile-api.md` lists 8 task stages and 7 creative stages; the catalog has 3 and 4 (changed by `2026_11_24_000200_simple_work_statuses`). | Another reason to read stages from the catalog and never from documentation. |
