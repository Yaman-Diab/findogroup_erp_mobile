# T06 — Mock engine: EntityConfig, models, FakeRecordsRepository
Phase: 2 Generic engine · Depends on: T04

## Start
1. `python tools/progress.py start T06` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity deals` · `python tools/api_entity.py entity tasks` · `python tools/api_entity.py entity proposals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Create the data/model layer that mimics the real records API so screens can later switch to the real API by swapping one class.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T06): <step>"`, `python tools/progress.py note T06 "resume at step N+1"`)
1. Read docs/api/ENTITIES.md (conventions + the entities). Create `features/records/domain`: `FieldDef` (key, type: text, longText, number, money, percent, date, time, enumChoice, relation(entityKey), file, lineItems, email, phone, link), `StageDef(index, labelAr, labelEn, tone)`, `EntityConfig` (key, labelKey, icon, stages, fields, requiredOnCreate, cardFields (max 3), ownerField, dateField, hasApproval, supportsKanban, relatedEntities), and `EntityRegistry`.
2. Entity configs (const Dart, one file per module group: workspace/sales/clients/projects) for the 24 entities of ENTITIES.md (+ employees, campaigns picker-only), field types and stage tones taken from ENTITIES.md and DESIGN_TOKENS.md "Stage tones".
3. Models: `RecordDto` (Map wrapper with typed getters, `lockVersion`), `RecordsPage(data, refs, meta)`, `RecordDetail(data, refs, related, comments, activity, warnings, abilities)`, `RecordQuery(q, statuses, mine, filters, from, to, sort, dir, page, perPage)`, `Abilities`.
4. `RecordsRepository` interface returning `Result<T>`: list, get, create, update(lockVersion), delete, transition, decide, addComment, options.
5. `FakeRecordsRepository`: loads `assets/mock/<entity>.json` lazily (cached); implements q-search (name, code, text fields, referenced names, stage names), status filter, mine, filter[field] with `me` and `__null__`, from/to, sort, paging; builds `refs`; computes `abilities` from `MockSession` (role + permissions all|own); validates transitions (pipeline: any adjacent or to won/lost; approval: 0→1, 1→2|3, 3→0; others: any index) and `decide` (approve→2, reject→3); optimistic locking (409 `Conflict` when lock_version differs; bumps version on write); latency from `MockBehavior`; in-memory persistence for the session.
6. `MockSession` with three presets (pm, sales_manager, developer), `MockBehavior` (latency, failNext, offline, role) injectable; DI registration `registerRecords()`.
7. Tests with small fixtures in `test/fixtures`: filtering, search, paging, sort, refs, mine/me, transition rules, decision, 409, abilities per role, failure injection.
8. Split into sub-steps (domain+configs / models+interface / fake repo / tests) and checkpoint after each.

## Acceptance
- `tools/check` PASS; repository tests cover every behavior listed above.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T06: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T06` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
