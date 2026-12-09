# T28 — Projects: Resource planning + Timesheets
Phase: 6 Projects & delivery · Depends on: T25

## Start
1. `python tools/progress.py start T28` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity allocations` · `python tools/api_entity.py entity timesheets` · `python tools/api_entity.py entity employees` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Capacity and time tracking.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T28): <step>"`, `python tools/progress.py note T28 "resume at step N+1"`)
1. Resource planning: per-employee utilization bars (Σ allocation % of active allocations; > 100% shown in bad tone), per-project team list, filters project/department; allocation form (project, employee, allocation %, hours).
2. Timesheets: week view (7-day strip), entries per day (project → task cascade picker, hours step 0.25, notes), day total (0-24 validation) and week total, "Submit week" (draft → pending approval), approver view (for roles with approve ability) using `DecisionSheet`; "My | Team" toggle by ability.
3. Wire `/projects/resource-planning` and `/projects/timesheets`. Tests: utilization math, hours validation, submit/approve flow, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T28: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T28` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
