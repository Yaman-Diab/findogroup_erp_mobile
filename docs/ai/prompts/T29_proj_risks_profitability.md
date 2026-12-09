# T29 — Projects: Risks & issues + Project profitability
Phase: 6 Projects & delivery · Depends on: T28

## Start
1. `python tools/progress.py start T29` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity risks` · `python tools/api_entity.py entity projects` · `python tools/api_entity.py entity timesheets` · `python tools/api_entity.py entity employees` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Risk register and computed profitability.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T29): <step>"`, `python tools/progress.py note T29 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Risks & issues: `risks` list grouped by project, priority chips (Low … Critical), overdue badge, stages Active/Pending/Completed/Archived; note in code/assumptions that there is no separate "issues" entity.
3. Project profitability (no API: ASSUMPTION, log it): `ProfitabilityService` (pure, unit-tested): revenue = `projects.amount`; cost = Σ approved timesheet hours × `employees.rate`; margin = revenue − cost; margin % ; per-project list with margin bar and tone (≥30% ok, 10-30% warn, <10% bad), portfolio summary, detail sheet with cost breakdown per employee, sort by margin.
4. Wire `/projects/risks-issues` and `/projects/project-profitability`. Tests: profitability math with fixtures, overdue rule, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T29: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T29` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
