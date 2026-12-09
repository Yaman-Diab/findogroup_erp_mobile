# T08 — Generic record list
Phase: 2 Generic engine · Depends on: T03, T06, T07

## Start
1. `python tools/progress.py start T08` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity leads` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
A reusable list that any entity screen embeds.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T08): <step>"`, `python tools/progress.py note T08 "resume at step N+1"`)
1. `RecordListCubit(EntityConfig, RecordQuery)`: load, refresh, loadMore (infinite scroll), debounced search (300 ms), stage filter, mine toggle, sort; states with `LoadStatus`.
2. `RecordListView` (a widget, not a page): search field, `FilterChipsRow` (All + stages), mine toggle when `ownerField` exists, sort sheet, list of `RecordCard`, footer loader, pull-to-refresh, skeletons, EmptyState (with create CTA when `abilities`/permission allows), ErrorState with retry (offline vs server wording).
3. `RecordCard`: generic rendering from `EntityConfig.cardFields` (title + code + `StageBadge`, then up to 3 meta fields formatted by type: money, date/relative due, percent bar, relation names from `refs`, owner avatar).
4. `core/format`: money (EGP), date, relative due, percent, number (Latin digits) with tests.
5. `RecordListPage(entityKey)` + route `/r/:entity` (inside the shell). Add `screenBuilder` support in the registry (if T04 did not) and wire ONE example: `/sales/leads` uses `RecordListPage(leads)`.
6. Tests: cubit tests (bloc_test) for search/filter/paging/refresh/error; widget tests for all states in ar and en; layout matrix.

## Acceptance
- `tools/check` PASS; Leads screen lists mock data with search, stage filter, paging.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T08: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T08` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
