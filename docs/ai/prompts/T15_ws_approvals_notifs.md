# T15 — Workspace: My approvals + Notifications
Phase: 3 Workspace · Depends on: T10

## Start
1. `python tools/progress.py start T15` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity notifications` · `python tools/api_entity.py entity proposals` · `python tools/api_entity.py entity contracts` · `python tools/api_entity.py entity timesheets` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.
   Endpoints: GET /approvals (mocked), POST .../decision, POST /notifications/read-all.

## Goal
Decide approvals and read notifications.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T15): <step>"`, `python tools/progress.py note T15 "resume at step N+1"`)
1. My approvals: list of pending (stage 1) approval-type records the user may approve (proposals, contracts, milestones, timesheets, acceptance, requirements) grouped by type, each with Approve/Reject → `DecisionSheet`; updates counts; "all caught up" empty state; tap → detail. Mimics `GET /approvals` (shape = ASSUMPTION).
2. Notifications: `records/notifications` (stage 0 unread / 1 read), unread first, priority indicator, tap marks read (PATCH status 1 with lock_version) and opens the target record (mock hidden `type`/`id` per push payload — ASSUMPTION), "Mark all read" (POST /notifications/read-all), unread badge updates.
3. Wire `/workspace/my-approvals` and `/workspace/notifications`. Tests: decision flow, mark read, mark all, counts update, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; approving/rejecting and reading notifications updates sidebar badges.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T15: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T15` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
