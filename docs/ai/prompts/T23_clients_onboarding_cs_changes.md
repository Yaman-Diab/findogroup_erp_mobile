# T23 — Clients: Onboarding + Customer success + Change requests
Phase: 5 Clients & contracts · Depends on: T21

## Start
1. `python tools/progress.py start T23` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity onboarding` · `python tools/api_entity.py entity health` · `python tools/api_entity.py entity changes` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Three smaller screens.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T23): <step>"`, `python tools/progress.py note T23 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Client onboarding: `onboarding` list (stages Active/Pending/Completed/Archived), client, owner, due; form.
3. Customer success: `health` records — top summary counts per stage (Healthy / Needs attention / At risk), list below, quick "update health" via transition.
4. Change requests: `changes` with 7 stages (Requested → Closed): list, detail highlighting original scope vs technical impact, schedule impact (days) and amount delta, stage actions; form (project, client, original, impact, days, amount).
5. Wire `/clients/client-onboarding`, `/clients/customer-success`, `/clients/change-requests`. Tests: summary counts, transitions, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T23: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T23` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
