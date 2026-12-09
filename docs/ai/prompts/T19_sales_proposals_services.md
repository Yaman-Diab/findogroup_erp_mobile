# T19 — Sales: Quotations & proposals + Services & prices
Phase: 4 Sales & CRM · Depends on: T11

## Start
1. `python tools/progress.py start T19` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity proposals` · `python tools/api_entity.py entity services` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Proposals with line items and the services price list.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T19): <step>"`, `python tools/progress.py note T19 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Proposals: list with stages (Draft, Pending approval, Approved, Rejected) and computed total (Σ qty × price); detail shows the line-items table and total; form uses `LineItemsEditor` plus "Add from services" picker that fills name and price; "Submit for approval" (0→1) and approve/reject via `DecisionSheet` when allowed.
3. Services & prices: list grouped by category with price and unit (EGP); generic form.
4. Wire `/sales/quotations-proposals` and `/sales/services-prices`. Tests: totals, submit/approve flow, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T19: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T19` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
