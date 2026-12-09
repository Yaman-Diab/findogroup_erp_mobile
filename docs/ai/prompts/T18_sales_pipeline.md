# T18 — Sales: Sales pipeline
Phase: 4 Sales & CRM · Depends on: T09, T16

## Start
1. `python tools/progress.py start T18` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity deals` · `python tools/api_entity.py entity leads` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Kanban of the sales process.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T18): <step>"`, `python tools/progress.py note T18 "resume at step N+1"`)
1. `/sales/sales-pipeline`: segmented toggle Deals | Leads; `PipelineBoard` with stages 0-6; column header shows count and (deals) total amount and weighted amount; card = name, client/lead, owner, amount, due; move via drag or menu (transition rules from the repo); moving to "Lost" prompts an optional note saved as a comment (ASSUMPTION: the API has no lost-reason field).
2. Filters: mine, owner, date range. Summary strip with conversion hints computed locally.
3. Tests: move updates column totals, filters, RTL column order, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T18: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T18` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
