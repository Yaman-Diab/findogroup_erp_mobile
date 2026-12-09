# T21 — Clients: Client accounts + client 360
Phase: 5 Clients & contracts · Depends on: T10

## Start
1. `python tools/progress.py start T21` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity clients` · `python tools/api_entity.py entity contacts` · `python tools/api_entity.py entity contracts` · `python tools/api_entity.py entity projects` · `python tools/api_entity.py entity renewals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Client list and a rich client detail.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T21): <step>"`, `python tools/progress.py note T21 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Client accounts: list with health stage chips (Healthy / Needs attention / At risk), industry, owner, phone/email; generic form.
3. Client 360 detail (custom, replaces generic detail for `clients`): header with health badge and quick actions; tabs Overview, Contacts, Contracts, Projects, Renewals, Activity — each tab embeds `RecordListView` filtered by `filter[client]=id` (lazy-loaded); summary tiles (active contracts value, open projects, next renewal) computed locally.
4. Wire `/clients/client-accounts`. Tests: tabs lazy load, summary math, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T21: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T21` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
