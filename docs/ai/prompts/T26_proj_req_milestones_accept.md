# T26 — Projects: Requirements + Milestones + Client acceptance
Phase: 6 Projects & delivery · Depends on: T25

## Start
1. `python tools/progress.py start T26` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity requirements` · `python tools/api_entity.py entity milestones` · `python tools/api_entity.py entity acceptance` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Three approval-driven delivery screens.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T26): <step>"`, `python tools/progress.py note T26 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Requirements & scope: grouped by project, priority chips (Low, Normal, High, Critical), approval flow (submit, approve/reject).
3. Milestones & deliverables: timeline per project (due date, stage, linked acceptance), overdue emphasis, approval flow, attachments.
4. Client acceptance: list showing client, project, milestone (deliverable), due; approve/reject via `DecisionSheet`; attachment (sign-off) preview.
5. Wire `/projects/requirements-scope`, `/projects/milestones-deliverables`, `/projects/client-acceptance`. Tests: grouping, approval flows, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T26: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T26` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
