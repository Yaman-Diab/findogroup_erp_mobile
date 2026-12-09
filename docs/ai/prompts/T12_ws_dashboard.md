# T12 — Workspace: My dashboard + counts
Phase: 3 Workspace · Depends on: T05, T10

## Start
1. `python tools/progress.py start T12` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity tasks` · `python tools/api_entity.py entity projects` · `python tools/api_entity.py entity notifications` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.
   Endpoints: GET /home, GET /counts (shape mocked).

## Goal
The landing screen of the app, plus real (mock-computed) badge counts.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T12): <step>"`, `python tools/progress.py note T12 "resume at step N+1"`)
1. Replace T05's `FakeCountsSource` with a source computed from the repositories: unread notifications, approvals waiting (mine). `NavBadgesCubit` refreshes on resume and after actions.
2. `HomeCubit(collection)` and the screen: greeting (name + time of day from `Clock`), "needs attention" cards (overdue tasks, approvals waiting, unread notifications, at-risk/delayed projects) that navigate to the right screen, collection chips `projects | tasks | approvals | requests` showing the work list of the chosen collection (requests = pending proposals + change requests, ASSUMPTION), pull-to-refresh.
3. Mark the /home shape as `ASSUMPTION(api)` in code and via `progress.py assume`.
4. Wire `/workspace/my-dashboard` in the registry. Tests: cubit, states, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; dashboard + sidebar badges show consistent numbers.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T12: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T12` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
