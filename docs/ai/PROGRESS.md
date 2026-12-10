# PROGRESS — single source of truth (maintained with `python tools/progress.py`)

Legend: ⬜ todo · 🔄 doing · ✅ done · ✅* done but unverified (could not run Flutter) · ⛔ blocked
Do not edit the table by hand. Commands: `next`, `status`, `start`, `done`, `block`, `note`, `assume`, `handoff`, `report` (see `tools/progress.py`).

## Task table
<!-- TABLE:START -->
| ID | Task | Depends | Status | Prompt | Note |
|---|---|---|---|---|---|
| T01 | Project setup & core | - | ✅ | docs/ai/prompts/T01_setup_core.md |  |
| T02 | Design tokens & theme | T01 | ✅ | docs/ai/prompts/T02_tokens_theme.md |  |
| T03 | Core widgets & gallery | T02 | ✅ | docs/ai/prompts/T03_core_widgets.md |  |
| T04 | Navigation registry & router | T03 | ✅ | docs/ai/prompts/T04_nav_registry_router.md |  |
| T05 | Sidebar drawer (start edge) | T04 | ✅ | docs/ai/prompts/T05_sidebar_drawer.md |  |
| T06 | Mock engine: EntityConfig, models, FakeRecordsRepository | T04 | ✅ | docs/ai/prompts/T06_record_engine.md |  |
| T07 | Mock data generator | T06 | ✅ | docs/ai/prompts/T07_mock_data.md |  |
| T08 | Generic record list | T03, T06, T07 | ✅ | docs/ai/prompts/T08_generic_list.md |  |
| T09 | Shared components: board, sheets, pickers | T03, T06 | ✅ | docs/ai/prompts/T09_shared_components.md |  |
| T10 | Generic record detail | T08, T09 | ✅ | docs/ai/prompts/T10_generic_detail.md |  |
| T11 | Generic record form | T09, T10 | 🔄 | docs/ai/prompts/T11_generic_form.md | resume at step 2 |
| T12 | Workspace: My dashboard + counts | T05, T10 | ⬜ | docs/ai/prompts/T12_ws_dashboard.md |  |
| T13 | Workspace: My tasks + My files | T10, T11 | ⬜ | docs/ai/prompts/T13_ws_tasks_files.md |  |
| T14 | Workspace: My calendar | T11 | ⬜ | docs/ai/prompts/T14_ws_calendar.md |  |
| T15 | Workspace: My approvals + Notifications | T10 | ⬜ | docs/ai/prompts/T15_ws_approvals_notifs.md |  |
| T16 | Sales: Leads + Sales activities | T10, T11 | ⬜ | docs/ai/prompts/T16_sales_leads_activities.md |  |
| T17 | Sales: Contacts & companies + Opportunities | T16 | ⬜ | docs/ai/prompts/T17_sales_contacts_opps.md |  |
| T18 | Sales: Sales pipeline | T09, T16 | ⬜ | docs/ai/prompts/T18_sales_pipeline.md |  |
| T19 | Sales: Quotations & proposals + Services & prices | T11 | ⬜ | docs/ai/prompts/T19_sales_proposals_services.md |  |
| T20 | Sales: Sales dashboard + Sales analytics | T16, T17, T18 | ⬜ | docs/ai/prompts/T20_sales_dashboard_analytics.md |  |
| T21 | Clients: Client accounts + client 360 | T10 | ⬜ | docs/ai/prompts/T21_clients_accounts.md |  |
| T22 | Clients: Contracts + Scope of work | T21 | ⬜ | docs/ai/prompts/T22_clients_contracts_scope.md |  |
| T23 | Clients: Onboarding + Customer success + Change requests | T21 | ⬜ | docs/ai/prompts/T23_clients_onboarding_cs_changes.md |  |
| T24 | Clients: Renewals & upselling + Client portal | T21, T09 | ⬜ | docs/ai/prompts/T24_clients_renewals_portal.md |  |
| T25 | Projects: Project portfolio + Project details | T10 | ⬜ | docs/ai/prompts/T25_proj_portfolio_details.md |  |
| T26 | Projects: Requirements + Milestones + Client acceptance | T25 | ⬜ | docs/ai/prompts/T26_proj_req_milestones_accept.md |  |
| T27 | Projects: Tasks & sprints | T25, T09 | ⬜ | docs/ai/prompts/T27_proj_tasks_sprints.md |  |
| T28 | Projects: Resource planning + Timesheets | T25 | ⬜ | docs/ai/prompts/T28_proj_resources_timesheets.md |  |
| T29 | Projects: Risks & issues + Project profitability | T28 | ⬜ | docs/ai/prompts/T29_proj_risks_profitability.md |  |
| T30 | Cross-module QA & hardening | T12, T13, T14, T15, T16, T17, T18, T19, T20, T21, T22, T23, T24, T25, T26, T27, T28, T29 | ⬜ | docs/ai/prompts/T30_qa_matrix.md |  |
| T31 | Handover docs & API readiness | T30 | ⬜ | docs/ai/prompts/T31_handover_docs.md |  |
<!-- TABLE:END -->

## Current handoff (replaced by every finished task)
<!-- HANDOFF:START -->
After T10: /r/:entity/:id opens RecordDetailPage via recordDetailPath. RecordDetailView reads RecordDetailCubit and handles forbidden, missing and conflict states. Comments may be null. The edit URL is reserved for T11.
<!-- HANDOFF:END -->

## Assumptions & decisions (one line each; verify against the real backend later)
- Mapping of entities to the 4 modules is ours (the real one comes from GET /catalog).
- GET /home, /calendar, /approvals, /search have no documented response shape: mocked.
- Sales dashboard, Sales analytics, Project profitability: no endpoint; computed client-side from lists.
- Client portal: no endpoint; information screen only. Scope of work: mapped to `requirements` (unconfirmed).
- Auth screens (login, reset password, device list) are out of scope for this phase.
- T01: Latin digits in Arabic and English. Currency labels are ج.م in Arabic and EGP in English.
- T01: Existing localized shell is retained for startup. Windows checks use cached packages and --no-pub.
- T05: Temporary badge source returns 3 unread notifications and 2 waiting approvals. T12 will derive counts from records.
- T06: Date filters use due or date when available, and created_at otherwise. Related children and initial role grants are local mock assumptions.
- T06: PM uses broad mock permissions. Sales manager writes sales records and own workspace records. Developer writes own tasks, files, notifications and timesheets. Verify all grants and the read access used by pickers against the backend.
- T06: List page size is locally capped at 100 and picker options at 50. Comments are separate from record versions.
- T07: Generated businesses, employees, amounts, dates, notes and attachment links are fictional. Attachment and file links use example.invalid.
- T08: Numeric and date formats use Latin digits and date fields use DD/MM/YYYY unless a due field uses relative wording.
- T08: List actions accept detail and create callbacks, which will be supplied by T10 and T11 when those routes exist.
- T09: File selection uses three local metadata samples. The board shows an adjacent drop target and a menu for every permitted move.
- T10: The edit URL is reserved with a placeholder until the generic form is installed in T11. Detail warnings use translation keys.
<!-- ASSUMPTIONS:END -->

## Reports (appended by `progress.py report`, one per task)

### T01 — Project setup & core 🔄 (2026-12-09)
Result: PASS
Built: strict Flutter setup, feature skeleton, Clock, config, typed failures, bilingual common keys and DI.
Files: primary paths lib/core/clock, lib/core/error, lib/core/config, lib/app/di.dart, test/core.
Tests: fixed clock and failure mapper, extended architecture and DI. Total passing: 17. Check: PASS.
Assumptions: Latin digits and EGP labels. Checks use cached packages.
Deviations from the prompt: existing working shell remains the Arabic startup view. Common keys were added alongside its existing navigation translations.
Known issues: none.

### T02 — Design tokens & theme 🔄 (2026-12-09)
Result: ✅
Built: visual tokens, Material controls, directional transitions, reusable highlight and warm backgrounds.
Files: 2 tests created; key paths: lib/core/design_system/tokens, lib/core/design_system/theme, test/core/design_tokens_test.dart.
Tests: 3 added; total passing: 20; check: PASS.
Assumptions: none.
Deviations from the prompt: reused the existing shell background.
Known issues: none.

### T03 — Core widgets & gallery 🔄 (2026-12-09)
Result: ✅
Built: interactive core controls, accessible overlays, gallery and bilingual layout harness.
Files: key paths lib/core/design_system/widgets, lib/core/design_system/gallery, test/helpers/pump_layout_matrix.dart, test/core/design_widgets_test.dart.
Tests: gallery layout and overlays across 8 combinations; all badge tones. Total passing: 22. Check: PASS.
Assumptions: none.
Deviations from the prompt: preserved the existing debug route while relocating the gallery to core.
Known issues: none.

### T04 — Navigation registry & router 🔄 (2026-12-09)
Result: ✅
Built: typed registry and route lookup, generated routes with optional builders, standalone debug gallery and route policy seam.
Files: key paths lib/app/shell/module_registry.dart, lib/app/router/app_router.dart, lib/app/router/route_policies.dart, test/app/app_shell_test.dart.
Tests: exact 4 modules and 33 routes, both translations, query locations, and gallery isolation. Total passing: 23. Check: PASS.
Assumptions: none.
Deviations from the prompt: retained the working sidebar for T05 to verify and extend.
Known issues: none.

### T05 — Sidebar drawer (start edge) 🔄 (2026-12-09)
Result: ✅
Built: accordion drawer, localized version footer, registry item counts, and start-edge layout.
Files: key paths lib/app/shell/sidebar, lib/app/shell/app_shell.dart, lib/core/data/counts_source.dart, test/app.
Tests: badges and all 8 drawer layout combinations. Total passing: 29. Check: PASS.
Assumptions: temporary counts are 3 notifications and 2 approvals.
Deviations from the prompt: reused the existing drawer and accordion.
Known issues: none.

### T06 — Mock engine: EntityConfig, models, FakeRecordsRepository 🔄 (2026-12-09)
Result: ✅
Built: 26 bilingual entity configs, record models and session-persistent mock repository, permissions, error/latency switches and DI.
Files: key paths lib/features/records/domain, lib/features/records/data/fake_records_repository.dart, lib/app/di.dart, test/features/records_repository_test.dart.
Tests: 9 added; filtering, search, paging, refs, roles, actions, conflicts and failure injection. Total passing: 38. Check: PASS.
Assumptions: local role matrix and related mappings, date field conventions and page limits.
Deviations from the prompt: role types are defined alongside the repository as a compilation dependency.
Known issues: app-wide record assets are generated in T07.

### T07 — Mock data generator 🔄 (2026-12-09)
Result: ✅
Built: seeded generators, realistic related data, three mock personas, schema validator and bundled asset smoke test.
Files: 27 mock JSON files, tools/gen_mock.py, tools/validate_mock.py, test/features/mock_assets_test.dart.
Tests: MOCK OK, stable hashes across two runs, repository smoke test. Total passing: 39. Check: PASS.
Assumptions: fictional records and reserved example.invalid placeholder links.
Deviations from the prompt: none.
Known issues: none.

### T08 — Generic record list 🔄 (2026-12-09)
Result: ✅
Built: paginated searchable lists, stage and mine filters, sort sheet, typed cards, formatting and Leads integration.
Files: key paths lib/features/records/presentation, lib/core/format/app_format.dart, lib/app/router/app_router.dart, test/features.
Tests: 12 added across formats, list logic, UI states, layout matrix and routing. Total passing: 51. Check: PASS.
Assumptions: Latin digits and DD/MM/YYYY. Detail and form callbacks are wired when those routes are introduced.
Deviations from the prompt: none.
Known issues: record detail and create routes are planned in T10 and T11.

### T09 — Shared components: board, sheets, pickers 🔄 (2026-12-09)
Result: ✅
Built: repository-backed board, allowed transitions, approval sheets, relation and mock attachment pickers, typed inputs, comment and history sections, gallery previews.
Files: key paths lib/features/records/presentation/widgets, lib/features/records/presentation/pages/record_components_gallery.dart, test/features/record_components_test.dart.
Tests: 6 added for bilingual layouts, drag and menu moves, decisions and picker behavior. Total passing: 57. Check: PASS.
Assumptions: three illustrative attachments and adjacent drag targets with a menu for every permitted move.
Deviations from the prompt: none.
Known issues: none.

### T10 — Generic record detail 🔄 (2026-12-09)
Result: ✅
Built: shell detail routes, facts, fields, attachments, related links, history, permission-gated actions and version conflict recovery.
Files: record_detail_page.dart, record_detail_cubit.dart, record_detail_view.dart and tests.
Tests: 12 added. Total passing: 69. Check: PASS.
Assumptions: detail warning codes are translation keys. The edit URL is reserved for T11.
Deviations: none.
Known issues: the form is installed in T11.
