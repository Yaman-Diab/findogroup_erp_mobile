# Flutter Architecture Proposal

> Phase 0 discovery document — **a proposal awaiting approval; no code has been written.**
> Based on backend commit `c788075` and the existing empty Flutter project
> (`findogroup_erp_mobile`, Flutter 3.41.6 stable, Dart SDK `^3.11.4`, default counter app,
> identifiers still `com.example.findogroup_erp_mobile`).
>
> Legend — **[V]** verified fact · **[R]** recommendation · **[T]** trade-off · **[?]** open question.

## 1. Architectural drivers

These facts, all verified in the backend, shape every decision below:

1. **The server owns the schema.** `GET /catalog` returns modules, pages, entities, fields, stages
   and the caller's permissions. 69 of 107 pages are one generic records experience
   (`CATALOG_ANALYSIS.md` §3).
2. **The server owns the rules.** Permissions, scoping, approvals, freezes, balances and totals are
   enforced server-side and reported as 403/409/422 with translated messages.
3. **The API is uniform.** One envelope for lists, one for details, one error shape.
4. **A mobile contract already exists**: bearer tokens, app config with forced update, catalog
   ETag, push registration, idempotent attendance punches.
5. **No realtime channel.** The web client polls (`/counts` every 60 s); pushes arrive through FCM.
6. **Two languages, two directions, two themes**, switchable at run time and stored on the account.

Consequence: the app is a **schema-driven client with a small number of hand-crafted feature
screens**, not 107 bespoke screens.

## 2. Evaluation of the preferred stack

| Preference | Verdict | Notes |
|---|---|---|
| Flutter + Dart | ✅ adopt | — |
| `flutter_bloc` / Cubit | ✅ adopt | Cubits for screen state; `Bloc` only where event streams help (search debounce can stay in a Cubit with a `Timer`/`EasyDebounce`). |
| Dio | ✅ adopt | Interceptors map cleanly onto the API's error model; upload progress and `CancelToken` are needed for attachments and search. |
| Repository pattern | ✅ adopt | One repository per API area, not per entity. |
| Clean Architecture "where appropriate" | ✅ adopt, **thin** | Three layers, but: no use-case classes that only forward a call; domain entities only where they differ from DTOs. See §4. **[T]** Full clean architecture on a schema-driven app triples the file count for no behaviour. |
| Feature-first organisation | ✅ adopt | With one caveat: the generic records engine is a *shared capability*, placed under `features/records/` and consumed by other features. |
| Dependency injection | ✅ `get_it` | Manual registration in one composition root. `injectable` code generation is optional; **[T]** it saves boilerplate but adds a build step — not needed at this size. |
| Centralised error handling | ✅ adopt | A sealed `Failure` hierarchy produced by one Dio interceptor/mapper. §7. |
| `go_router` | ✅ adopt | `StatefulShellRoute` for bottom navigation, typed deep links, redirect guard driven by the session Cubit. |
| `flutter_screenutil` | ⚠️ adopt **with limits** | See §2.1. |
| EasyLocalization | ✅ adopt for **UI chrome only** | Catalog labels and server messages are *data*, not app strings. See §9. |
| `flutter_secure_storage` | ✅ adopt | Token only. Everything else goes to the ordinary cache. |
| Cached network images | ✅ `cached_network_image` | Must pass `httpHeaders: {Authorization}` — attachments are private (`AUTHENTICATION_AND_SECURITY.md` §5). Cache keyed by attachment id; cleared on sign-out. |
| Native push notifications | ✅ `firebase_messaging` + `flutter_local_notifications` | Backend already targets FCM for Android and iOS. |

Additional packages proposed **[R]**: `equatable` or `freezed` (state/value equality), `json_serializable` (typed DTOs
only), `intl`, `geolocator` (attendance), `file_picker` + `image_picker` (attachments), `record`
(voice notes — the web client records them), `open_filex`/`share_plus` (downloaded files),
`package_info_plus` + `device_info_plus` (`X-App-Version`, `device_name`), `connectivity_plus`,
`hive_ce` (small local cache), `local_auth` (optional app lock), `url_launcher` (store links,
`tel:`/`mailto:`), `fl_chart` (dashboards, later phase), `bloc_test` + `mocktail` (tests).
Each is a recommendation to confirm in Phase 1, not a commitment.

### 2.1 `flutter_screenutil` — use with limits **[T]**

It scales sizes proportionally to a design frame. That is convenient on phones and harmful in two
cases the brief explicitly requires: *different screen sizes* (tablets get oversized UI) and
accessibility (it can fight the system text scale).

Recommendation: keep it, initialised with a 390 × 844 design frame, `minTextAdapt: true`, and

- use `.w/.h/.r` for spacing and radii through the `AppSpacing`/`AppRadii` tokens only — never
  inline in widgets;
- do **not** scale font sizes with `.sp`; type sizes come from `AppTextStyles` and respect
  `MediaQuery.textScaler` (clamped to a sane maximum);
- above a tablet breakpoint (≥ 600 dp) switch to breakpoint-driven layouts (master–detail) instead
  of scaling further.

Alternative if the team prefers: no ScreenUtil at all, with `LayoutBuilder` breakpoints — simpler
and more predictable; costs a little more layout work on small phones.

## 3. High-level structure

```
┌──────────────────────────── Presentation ────────────────────────────┐
│ go_router · Screens · Widgets · Cubits/States · design system        │
└───────────────▲──────────────────────────────────▲───────────────────┘
                │ depends on                       │
┌───────────────┴───────────── Domain ─────────────┴───────────────────┐
│ Catalog model · ErpRecord · RecordQuery · Failure · repo contracts   │
└───────────────▲───────────────────────────────────────────────────────┘
                │ implemented by
┌───────────────┴────────────── Data ───────────────────────────────────┐
│ Repository impls · Remote data sources (Dio) · DTOs/mappers · cache   │
└────────────────────────────────────────────────────────────────────────┘
         Core: DI · network · storage · routing · theme · l10n · utils
```

Dependency rule: presentation → domain ← data. Core is used by all three and depends on none.

## 4. Layer responsibilities (and what we deliberately skip)

| Layer | Contains | Deliberately **not** |
|---|---|---|
| Presentation | Screens, widgets, Cubits, immutable states, UI-only view models (e.g. `RecordCardVm`) | No Dio, no JSON, no storage |
| Domain | Pure Dart: `Catalog`, `EntityDef`, `FieldDef`, `ErpRecord`, `RecordDetail`, `RecordQuery`, `Abilities`, `Session`, `Failure`, repository interfaces | No use-case class unless it holds real logic. Candidates that qualify: `ResolveStartRoute` (config → token → session → catalog), `BuildRecordPayload` (form values → API payload per field type), `PunchAttendance` (location + idempotency key orchestration) |
| Data | `*Api` classes (one per endpoint group), DTOs, mappers, repository implementations, cache stores | No business rules. No "local validation" beyond what the catalog states |
| Core | DI, `ApiClient`, interceptors, `Failure` mapping, secure storage, cache, router, theme tokens, localisation helpers, formatters, shared widgets | No feature knowledge |

**Rule of thumb [R]:** if a class would contain only `return repository.x();`, it does not exist.

## 5. The dynamic record system

This is the heart of the app. Design goals: one implementation for 69 pages; easy to specialise;
no giant Cubit.

### 5.1 Building blocks

| Piece | Kind | Scope / lifetime | Responsibility |
|---|---|---|---|
| `CatalogRepository` | data | app | `GET /catalog` with ETag; persists last good copy per user |
| `CatalogCubit` | presentation | app (above router) | exposes `Catalog`; reloads on resume/sign-in |
| `RecordsRepository` | data | app | list, detail, create, update, delete, transition, decide, comment, options — **generic over `type`** |
| `RecordListCubit` | presentation | **one per list screen**, created with `(type, preset)` | query state (search, status, filters, sort), paging, refresh |
| `RecordDetailCubit` | presentation | **one per open record** `(type, id)` | detail envelope, transition/decision/comment/delete actions, conflict handling |
| `RecordFormCubit` | presentation | **one per form** | field values, dirty flag, server error mapping, submit with `lock_version` |
| `RefPickerCubit` | presentation | per picker | search-as-you-type against `/options`, `where`/`status` constraints |
| `FieldRendererRegistry` | presentation | app | `FieldType → display widget` and `FieldType → input widget` |
| `EntityPresentationRegistry` | presentation | app | per-entity overrides: card layout, icon, default sort, list presets, "mobile suitability" |
| `RecordChangeBus` | core | app | broadcast `RecordChanged(type, id, kind)` after any write |

"Generic" lives in the **repository and widgets**, not in one Cubit: every Cubit instance is small,
parameterised by `type`, and disposed with its screen.

### 5.2 Rendering pipeline

```
PageDef.kind ──► ScreenResolver
   ├─ composite kind (dash, inbox, attendance, …) → dedicated feature screen (or "not on mobile")
   └─ entity kind / board:<type> / preset kind    → RecordListScreen(type, preset)
                                                      │ tap
                                                      ▼
                                              RecordDetailScreen(type, id)
                                                      │ edit / create
                                                      ▼
                                              RecordFormScreen(type, id?)
```

- **List card** = `EntityPresentation.card(record, refs, catalog)`; default derives title from
  `name`, subtitle from the first two `columns`, trailing status chip, and `code` as caption.
- **Detail** = sections built from `fields`: key facts grid → line items → long text → related →
  comments → activity; actions come **only** from `abilities`.
- **Form** = one input per field from the registry, in catalog order, with app-side grouping for
  long forms. Client validation = required + type/length/range from the catalog; then the server's
  422 is mapped back onto fields by key (`items.0.price` style keys included); unmatched keys
  (`status`, `action`) go to a banner.

### 5.3 Specialisation without forking

A feature that needs more than the generic screen composes the same parts:

- **Preset only** (e.g. "My tasks", "My leave", "My payslips", notifications): a route that opens
  `RecordListScreen` with a preset (`mine`, fixed `status`, default sort). No new code.
- **Custom card or detail section** (e.g. task card with priority and due date; leave detail
  showing `days`): register an `EntityPresentation` override.
- **Custom flow** (attendance, approvals inbox, home, unified inbox, dashboards): a dedicated
  feature with its own Cubit and repository, which may *use* `RecordsRepository` for the record
  parts (an approval decision is still `POST …/decision`).

### 5.4 Cache invalidation

After any successful write the repository emits on `RecordChangeBus`. Subscribers:
list Cubits of the same type refresh; the detail Cubit of that record replaces its state with the
returned envelope; home, counts and approvals refresh. This mirrors the web client, which
invalidates every aggregate view after any write.

### 5.5 Concurrency contract

- Updates always send the `lock_version` captured **when the form opened**.
- 409 → the form shows the server message with "Load latest"; edits are not auto-merged
  (same behaviour as the web client).
- Transition/decision 409 → reload detail and inform.
- Only `POST /attendance/punch` is retried automatically (it is idempotent via
  `Idempotency-Key`). No other POST is auto-retried.

## 6. Proposed folder structure (illustrative)

```
lib/
├─ main.dart, app.dart                 # bootstrap, MultiBlocProvider, MaterialApp.router
├─ core/
│  ├─ di/                              # get_it composition root
│  ├─ config/                          # flavors, base URL, build info
│  ├─ network/                         # ApiClient (Dio), interceptors, Failure mapper, json helpers ({} vs [])
│  ├─ storage/                         # SecureTokenStore, CacheStore (hive)
│  ├─ routing/                         # go_router, guards, deep-link parser
│  ├─ theme/                           # AppColors, AppTextStyles, AppSpacing, AppRadii, ThemeData builders
│  ├─ l10n/                            # locale controller, formatters (money, dates, Latin digits)
│  ├─ catalog/                         # Catalog model, CatalogRepository, CatalogCubit, label helpers
│  ├─ session/                         # Session model, SessionCubit, permission helpers
│  ├─ push/                            # FCM wiring, notification tap routing
│  ├─ widgets/                         # buttons, inputs, sheets, chips, states (empty/loading/error)
│  └─ utils/
├─ features/
│  ├─ startup/                         # splash, forced update, maintenance
│  ├─ auth/                            # sign-in, forgot password, devices
│  ├─ records/                         # THE generic engine
│  │  ├─ data/        (records_api, dto, records_repository_impl)
│  │  ├─ domain/      (erp_record, record_detail, record_query, abilities, records_repository)
│  │  └─ presentation/
│  │     ├─ list/     (record_list_cubit, record_list_screen, filters_sheet, record_card)
│  │     ├─ detail/   (record_detail_cubit, record_detail_screen, sections/, workflow_bar)
│  │     ├─ form/     (record_form_cubit, record_form_screen, inputs/, line_items_editor)
│  │     ├─ picker/   (ref_picker_cubit, ref_picker_sheet)
│  │     └─ registry/ (field_renderers, entity_presentations)
│  ├─ attachments/                     # upload queue, viewer, voice notes
│  ├─ home/                            # role-based home desk, counts
│  ├─ notifications/
│  ├─ approvals/
│  ├─ attendance/                      # today, punch, points
│  ├─ leave/                           # thin: presets + balance display over records
│  ├─ tasks/                           # thin: presets + card/detail overrides
│  ├─ creative/                        # design/video requests: overrides + requester approval
│  ├─ account/                         # profile, preferences, password
│  └─ (later) dashboards/, inbox/, calendar/, …
└─ gen/                                # generated code (json_serializable), if any
assets/  fonts/ (IBM Plex Sans Arabic, IBM Plex Mono) · brand/ · translations/ (ar.json, en.json)
test/    unit/ · bloc/ · widget/ · golden/
```

Thin features (`tasks`, `leave`, `creative`) contain presets and overrides only — a few files each.

## 7. Networking and error handling

One `ApiClient` wraps Dio. Interceptor order:

1. **Headers**: `Accept`, `X-Locale`, `Authorization` (when a token exists).
2. **Failure mapping** — converts every non-2xx/transport error into one sealed type:

| `Failure` | From | Default UI |
|---|---|---|
| `Unauthorized` | 401 | sign out once, go to sign-in |
| `Forbidden(message)` | 403 | message; hide action |
| `NotFound(message)` | 404 | pop screen, refresh list |
| `Conflict(message)` | 409 | reload, offer redo |
| `ValidationFailure(message, errors)` | 422 | field errors + banner |
| `RateLimited(retryAfter)` | 429 | wait; disable button |
| `Maintenance(message)` | 503 | retry state |
| `NetworkFailure` | timeout / no connection | offline state, manual retry |
| `UnknownFailure` | anything else | generic error |

Repositories throw `Failure`; Cubits catch and emit it in state. **[T]** `Either<Failure, T>`
(dartz/fpdart) is an alternative; exceptions are proposed because they keep repository signatures
plain and Cubits already centralise handling. Either works — pick one and apply it everywhere.

Other rules: every list/search request carries a `CancelToken` cancelled on new input or screen
dispose; timeouts 15 s connect / 30 s receive (longer for uploads); the server message is shown
verbatim (it is already localised); a JSON helper normalises PHP's empty-map `[]` to `{}`
(`API_REFERENCE.md` §1).

## 8. State, session and start-up

```
Splash → GET /app/config ─ update_required? → ForcedUpdateScreen
       → token stored? ─ no → SignIn
       → GET /me (401 → SignIn) → GET /catalog (If-None-Match) → register push → Home
```

- `SessionCubit` (app scope): `unknown | signedOut | signedIn(session)`. The router's `redirect`
  reads it. A single place handles 401 so parallel failures cause one sign-out.
- Locale and theme come from `session.user` after sign-in and are written back with
  `PATCH /me/preferences` when changed in the app.
- Counts (`GET /counts`): refreshed on app resume, after a push, and after writes — no fixed
  background polling on mobile.
- Use `server_time` from `/app/config` and `/attendance/today` for anything time-sensitive; never
  the device clock.

## 9. Localisation

| Text | Source in the app |
|---|---|
| App chrome (buttons, titles, empty states) | EasyLocalization `assets/translations/{ar,en}.json` — written for mobile, reusing wording from the web's `strings.ts` where it exists |
| Module / page / entity / field / stage / role labels | the catalog's `{ar,en}` objects via a `label(Label)` helper |
| Validation and business messages | server response, already localised through `X-Locale` |

Formatting must match the web client **[V from `resources/js/lib/i18n.ts`]**: Arabic uses **Latin
digits** (`ar-EG-u-nu-latn`), English uses `en-GB`; money is `<number> <currency>` with the
currency label `ج.م.` / `EGP`; dates are Gregorian "23 Nov 2026" style. In Dart, `intl`'s Arabic
locales default to Arabic-Indic digits for some patterns, so formatters must explicitly force
Latin digits (e.g. `DateFormat.useNativeDigitsByDefaultFor('ar', false)` and number formatting via
an `en` pattern with Arabic words) — to be verified in Phase 1 with golden tests.

Direction follows locale (`Directionality` from `MaterialApp.locale`); layouts use
`EdgeInsetsDirectional`/`AlignmentDirectional` exclusively; emails, phones, URLs, codes and numbers
are forced LTR islands, as on the web.

## 10. Design system architecture

Detailed tokens: `DESIGN_SYSTEM.md`. Structure **[R]**:

- `AppColors` — a `ThemeExtension<AppColors>` with a `light` and a `dark` instance holding every
  semantic token (background, surface, card, text, border, brand, success/warning/danger/info, the
  seven status tones, chart palette). Widgets read `context.colors.x`; **no hex literals outside
  this file**.
- `AppTextStyles` — a `ThemeExtension` built on IBM Plex Sans Arabic (both scripts) and IBM Plex
  Mono (codes, numeric columns), with named roles (display, title, body, label, caption, numeric).
- `AppSpacing`, `AppRadii`, `AppShadows`, `AppDurations` — constant token classes.
- `AppTheme.light()/dark()` assemble `ThemeData` (Material 3) from the tokens and theme the
  standard components (buttons, inputs, chips, sheets, navigation bar) once.
- Reusable components in `core/widgets/`: `AppButton`, `AppTextField`, `StatusChip` (tone from the
  stage-tone table), `RecordCard`, `SectionCard`, `AppSheet`, `EmptyState`, `ErrorState`,
  `SkeletonList`, `Avatar`, `CodeChip`.
- Theme mode: `light | dark | system`, mirrored to the account.
- Motion: tokens for duration/curve; all non-essential animation disabled when
  `MediaQuery.disableAnimations` is true or the account's `reducedMotion` preference is set.

## 11. Offline and caching policy

| Class | Examples | Policy |
|---|---|---|
| Safe to view offline | catalog, session snapshot, last loaded lists and opened records, own payslips already opened | cache per user; show with a "last updated" marker; read-only |
| Safe to draft offline | a new leave request, expense, comment text, form in progress | keep as a local draft; **submit only when online, by explicit user action** |
| Online only | approve/reject, stage transitions, attendance punch, attachment upload, anything financial | require a connection; disable the action offline |
| Always server-verified | permissions, abilities, balances, totals, attendance time/location, lock versions | never decided on device |

No background sync queue in v1 **[T]**: queued writes would have to replay against records whose
`lock_version`, stage or approval state may have changed, and most POSTs are not idempotent.

## 12. Push notifications and deep links

- Register with `POST /me/push-devices` after sign-in and on token refresh.
- Payload `data = { notification_id, type, id }` → route `/r/:type/:id`, then mark the notification
  read.
- Internal route scheme: `/home`, `/m/:module/:page`, `/r/:type/:id`, `/r/:type/new`,
  `/attendance`, `/approvals`, `/notifications`, `/account`.
- Web links (`https://<host>/<module>/<page>?record=<type>:<id>`) can be mapped to `/r/:type/:id`
  if verified app links are later enabled (needs two static files on the server — see
  `MOBILE_API_REQUIREMENTS.md`).

## 13. Testing strategy **[R]**

| Level | Focus |
|---|---|
| Unit | catalog parsing, record value readers, payload builder per field type, `{}`/`[]` tolerance, failure mapping, formatters (Latin digits, RTL) |
| Bloc | list paging/filtering, form submit incl. 409/422 mapping, session/401 handling |
| Widget / golden | field renderers and core components in 4 variants: ar-light, ar-dark, en-light, en-dark |
| Contract | recorded fixtures from a staging server for `/me`, `/catalog`, list and detail envelopes |
| Integration | sign-in → list → create → transition → approve, against staging (needs test accounts) |

## 14. Environments and build

- Flavors `dev`, `staging`, `prod` with the API base URL injected at build time. Only the
  production URL is known today **[?]**.
- Application id / bundle id must be changed from `com.example.*` before Firebase setup **[?]**.
- `X-App-Version` = `package_info_plus` version, compared by the server with `version_compare`.

## 15. Risks in this architecture

| Risk | Mitigation |
|---|---|
| Generic screens feel like "a database browser" | Per-entity presentation overrides for the 6–8 high-traffic types; dedicated flows for attendance, approvals, home |
| Catalog changes break the app | Tolerant parsing; unknown kinds/types fall back or hide; contract tests |
| Long generic forms on a phone | Grouping heuristic, sticky submit, per-entity field ordering overrides |
| Arabic digit/date formatting drift from the web | Central formatters + golden tests |
| Large private media | Authenticated image loader, size limits, cancelable uploads with progress |
