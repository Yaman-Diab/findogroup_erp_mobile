# T27 — Projects: Tasks & sprints
Phase: 6 Projects & delivery · Depends on: T25, T09

## Start
1. `python tools/progress.py start T27` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity tasks` · `python tools/api_entity.py entity sprints` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Delivery board and sprint management.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T27): <step>"`, `python tools/progress.py note T27 "resume at step N+1"`)
1. Tabs Board | List | Sprints. Board columns = the 8 task stages; filters project, sprint, mine, priority; card shows code, name, priority dot, story points, owner avatar, due, dependency indicator; move via drag/menu (respect abilities).
2. Sprints tab: sprint list (active first) with date range and progress (done points / total points); sprint detail with task list and a simple burndown chart (fl_chart, computed from tasks — ASSUMPTION); create/edit sprint via generic form.
3. Task form: sprint and dependency pickers limited to the chosen project; points, estimate, hours, Jira key.
4. Wire `/projects/tasks-sprints`. Tests: sprint progress math, burndown data (unit), board move, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T27: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T27` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
