# T14 — Workspace: My calendar
Phase: 3 Workspace · Depends on: T11

## Start
1. `python tools/progress.py start T14` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity calendar` · `python tools/api_entity.py entity tasks` · `python tools/api_entity.py entity milestones` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.
   Endpoints: GET /calendar?from&to (shape mocked).

## Goal
Month grid + agenda.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T14): <step>"`, `python tools/progress.py note T14 "resume at step N+1"`)
1. `CalendarRepository.range(from,to)` mimicking `GET /calendar`: merges `calendar` records with due dates of my tasks and milestones, deal due dates (ASSUMPTION about what the endpoint returns; log it).
2. UI: month grid with event dots (RTL-correct; week starts Saturday in ar and Monday in en — ASSUMPTION), day selection → agenda list, today shortcut, category/kind filter chips, color by kind. Tap an entry → generic detail; "New event" → generic form for `calendar` (category, project, date, time).
3. Wire `/workspace/my-calendar`. Tests: range merge (unit), month navigation, RTL grid order, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; navigating months and days works; events open their detail.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T14: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T14` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
