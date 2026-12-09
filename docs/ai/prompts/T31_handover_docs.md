# T31 — Handover docs & API readiness
Phase: 7 Finish · Depends on: T30

## Start
1. `python tools/progress.py start T31` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Make the later switch to the real API mechanical.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T31): <step>"`, `python tools/progress.py note T31 "resume at step N+1"`)
1. `docs/ARCHITECTURE.md` (layers, folders, engine, navigation registry, how to add a module/screen/entity) — short and current, no history.
2. `docs/API_READINESS.md`: table screen → endpoints → repository methods needed → status (ready / needs verification); list every ASSUMPTION from PROGRESS.md (GET /home, /calendar, /approvals, /search shapes; computed analytics/profitability; scope-of-work mapping; portal); step-by-step plan to replace `FakeRecordsRepository` with a Dio-based `RemoteRecordsRepository` (auth interceptor, X-Locale/X-App-Version headers, catalog caching with ETag/If-None-Match, lock_version/409 handling, 422 mapping, abilities-driven UI, push payload).
3. Update `README.md` (run, test, mock mode, structure). Remove `docs/ai` references only if the user asks (do not delete them).
4. Final `tools/check`, then print the final message from RUNNER §9.

## Acceptance
- All docs exist and match the code; `tools/check` PASS; `progress.py next` prints ALL DONE.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T31: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T31` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
