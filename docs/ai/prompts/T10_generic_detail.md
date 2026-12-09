# T10 — Generic record detail
Phase: 2 Generic engine · Depends on: T08, T09

## Start
1. `python tools/progress.py start T10` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity deals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
A reusable, ability-driven detail page for any entity.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T10): <step>"`, `python tools/progress.py note T10 "resume at step N+1"`)
1. `RecordDetailCubit` + `RecordDetailPage(entity, id)` at `/r/:entity/:id`: header (code, name, `StageBadge`, owner), key-facts grid from config, field sections (formatted values; relation fields tap through to `/r/<entity>/<id>`), attachments, related records (from `related[]` / `relatedEntities`), comments (when not null), activity timeline, warnings banner.
2. Action bar driven by `abilities`: Edit (→ form route), Delete (confirm; hidden if not allowed), Move stage (`StageTransitionSheet`), Approve/Reject (`DecisionSheet`) when `abilities.approve`. After an action: refresh + toast. 409 shows a conflict banner with "Reload".
3. States: skeleton, error (retry), not found, forbidden (403), ready. Extend `EntityConfig` with `detailSections` if needed.
4. Tests: cubit tests; widget tests per role (pm vs developer abilities), actions, conflict, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; opening any lead/deal/task shows a correct detail with role-aware actions.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T10: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T10` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
