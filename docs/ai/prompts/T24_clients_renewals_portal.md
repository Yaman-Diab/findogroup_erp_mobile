# T24 — Clients: Renewals & upselling + Client portal
Phase: 5 Clients & contracts · Depends on: T21, T09

## Start
1. `python tools/progress.py start T24` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity renewals` · `python tools/api_entity.py entity contracts` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Renewal pipeline and the not-available portal screen.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T24): <step>"`, `python tools/progress.py note T24 "resume at step N+1"`)
1. Renewals & upselling: toggle Board | List; `PipelineBoard` with stages 0-6 (renewals use the pipeline stages); header totals; "upcoming renewals" strip (due within 90 days of the Clock date) with contract and amount; detail links to client and contract; form.
2. Client portal (no API): a polished informational screen (EmptyState style) saying the portal is available on the web, with a disabled "Open on web" button; ASSUMPTION logged.
3. Wire `/clients/renewals-upselling` and `/clients/client-portal`. Tests: upcoming-window rule, board move, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T24: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T24` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
