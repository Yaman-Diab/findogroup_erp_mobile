# T09 — Shared components: board, sheets, pickers
Phase: 2 Generic engine · Depends on: T03, T06

## Start
1. `python tools/progress.py start T09` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity leads` · `python tools/api_entity.py entity proposals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Build the reusable pieces used by detail/form screens and the pipeline/kanban screens.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T09): <step>"`, `python tools/progress.py note T09 "resume at step N+1"`)
1. `PipelineBoard`: horizontal stage columns (snap paging, RTL-aware), per-column count and money sum (optional), card builder, move via long-press drag AND a card menu "Move to…" (accessible fallback); calls `RecordsRepository.transition`.
2. `StageTransitionSheet` (shows `abilities.transitions` only) and `DecisionSheet` (approve/reject + note ≤ 1000, validation).
3. `RelationPicker` (searchable bottom sheet over `repository.options`, clear value), `AttachmentTile` + mock `AttachmentPicker` (choose from sample files; shows name/size/mime icon; no file_picker package), `LineItemsEditor` (name, qty, price, totals, add/remove), `DateField`, `TimeField`, `MoneyField`, `PercentSlider`.
4. `CommentsSection` (list + composer, `abilities.comment`), `ActivityTimeline`, `RelatedRecordsSection`, `WarningBanner`, `KeyValueRows`.
5. Add all of them to the gallery. Tests: widget tests in ar/en, layout matrix, board move test (drag and menu), decision validation.

## Acceptance
- `tools/check` PASS; gallery shows every component; PipelineBoard works with leads mock.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T09: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T09` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
