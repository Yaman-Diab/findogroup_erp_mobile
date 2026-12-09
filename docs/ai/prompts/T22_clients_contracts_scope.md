# T22 — Clients: Contracts + Scope of work
Phase: 5 Clients & contracts · Depends on: T21

## Start
1. `python tools/progress.py start T22` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity contracts` · `python tools/api_entity.py entity requirements` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Contracts with approval flow and the (assumed) scope-of-work screen.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T22): <step>"`, `python tools/progress.py note T22 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Contracts: stages (Draft, Pending approval, Approved, Rejected); card shows client, category, dates, amount, "expiring soon" badge (end within 60 days of the Clock date); detail shows a start→end timeline, payment `schedule` (render lines like `date : amount` as rows, else plain text), attachment preview, approval actions; form validates end >= start.
3. Scope of work (ASSUMPTION — unconfirmed mapping, log it): `requirements` grouped by project with the client name, tabs Approved / Pending / All, priority chips (0 Low … 3 Critical). Keep it isolated so it can be re-pointed easily.
4. Wire `/clients/contracts` and `/clients/scope-of-work`. Tests: expiry rule, schedule parsing, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T22: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T22` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
