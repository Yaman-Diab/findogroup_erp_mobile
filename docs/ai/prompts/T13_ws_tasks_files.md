# T13 — Workspace: My tasks + My files
Phase: 3 Workspace · Depends on: T10, T11

## Start
1. `python tools/progress.py start T13` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity tasks` · `python tools/api_entity.py entity files` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Personal task list and personal files.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T13): <step>"`, `python tools/progress.py note T13 "resume at step N+1"`)
1. My tasks: `records/tasks` with `mine=true`; stage chips with all 8 task stages; toggle "group by due" (Overdue / Today / This week / Later); priority dot (0-3), project name, due, points and hours/estimate on the card; quick stage move (swipe or menu → transition, respecting abilities); open generic detail; create via generic form.
2. My files: `records/files` mine; file-type icons from attachment mime; link open (mock snackbar), attachment preview sheet, add file via `AttachmentPicker` + project picker (creates a `files` record).
3. Wire `/workspace/my-tasks` and `/workspace/my-files`. Tests: grouping logic (unit), quick move, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; both screens work end-to-end on mock data.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T13: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T13` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
