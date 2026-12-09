# T07 — Mock data generator
Phase: 2 Generic engine · Depends on: T06

## Start
1. `python tools/progress.py start T07` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Generate realistic, consistent mock data for every entity with a deterministic script (never write the JSON by hand).

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T07): <step>"`, `python tools/progress.py note T07 "resume at step N+1"`)
1. Write `tools/gen_mock.py` (stdlib only, fixed random seed) producing `assets/mock/<entity>.json` for: employees 15, campaigns 6, clients 18, contacts 30, leads 40, deals 30, proposals 20, services 14, activities 40, contracts 16, requirements 30, onboarding 10, health 18, renewals 12, changes 14, projects 14, sprints 12, tasks 90, milestones 30, allocations 30, timesheets 80, risks 24, acceptance 16, calendar 30, notifications 25, files 24. Each record: ULID-like 26-char id, code (e.g. `DL-0001`), name, status, entity fields exactly per ENTITIES.md, `lock_version` 1, created_by, created_at, updated_at.
2. Consistency: every ref id exists; contract end > start; project dates inside the contract; timesheets in the last 8 weeks before 2026-12-08 and only on active projects; allocations per employee mostly <= 100% with 2-3 over-allocated; realistic stage distributions (some overdue, some at-risk/delayed projects, some pending approvals); amounts in EGP; progress 0-100 correlated with stage; some records owned by the three MockSession personas so "mine" is non-empty.
3. Names: mostly Arabic business/person names (Egyptian context) with a few English ones; notes short. Add `assets/mock/session.json` (3 personas) and register all assets in pubspec if not covered by the folder entry.
4. `tools/validate_mock.py`: checks referential integrity, required fields (parse required from the openapi via `tools/api_entity.py` functions), enum/stage ranges, date order. It must print `MOCK OK` or a short error list.
5. Run both scripts; add one smoke test that loads EVERY real mock file through `FakeRecordsRepository` and lists page 1.

## Acceptance
- `python tools/validate_mock.py` prints MOCK OK; `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T07: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T07` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
