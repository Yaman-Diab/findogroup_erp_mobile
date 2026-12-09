# T17 — Sales: Contacts & companies + Opportunities
Phase: 4 Sales & CRM · Depends on: T16

## Start
1. `python tools/progress.py start T17` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity contacts` · `python tools/api_entity.py entity clients` · `python tools/api_entity.py entity deals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Contacts/companies directory and opportunity list.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T17): <step>"`, `python tools/progress.py note T17 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Contacts & companies: two tabs (Contacts | Companies = `clients`); contact card (name, job, company, phone/email actions mocked); company card (industry, owner, health stage); both open generic detail/form.
3. Opportunities: `deals` list with a header strip (open pipeline value, weighted value = amount × probability), probability bar on cards, stages 0-6; detail shows lead, client and related proposals.
4. Wire `/sales/contacts-companies` and `/sales/opportunities`. Tests: totals math (unit), tabs, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T17: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T17` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
