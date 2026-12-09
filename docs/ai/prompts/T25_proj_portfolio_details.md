# T25 — Projects: Project portfolio + Project details
Phase: 6 Projects & delivery · Depends on: T10

## Start
1. `python tools/progress.py start T25` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity projects` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Portfolio overview and the project hub.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T25): <step>"`, `python tools/progress.py note T25 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Project portfolio: summary strip (counts per stage: Planned, Active, At risk, Delayed, Completed), cards with progress ring, stage badge, client, dates, amount; filters (mine, stage), sort by end date/progress.
3. Project details (`/projects/project-details`): if opened from the sidebar, first show a searchable project picker; deep link `/projects/project-details/:id`. Hub header (name, client, stage, progress) and tabs: Overview (KPIs: progress, days remaining from the Clock, budget amount, owner, technical lead, contract), Tasks, Milestones, Requirements, Team (allocations), Timesheets, Risks, Changes, Files, Activity — each tab embeds `RecordListView` filtered by `filter[project]=id`, lazy-loaded (later tasks may replace tabs with richer widgets).
4. Wire both registry items. Tests: picker, tabs lazy load, deep link, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T25: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T25` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
