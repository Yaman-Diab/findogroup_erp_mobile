# T16 — Sales: Leads + Sales activities
Phase: 4 Sales & CRM · Depends on: T10, T11

## Start
1. `python tools/progress.py start T16` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity leads` · `python tools/api_entity.py entity activities` · `python tools/api_entity.py entity deals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Lead management with activity logging.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T16): <step>"`, `python tools/progress.py note T16 "resume at step N+1"`)
1. Reuse the generic record engine (T06-T11) and design-system widgets (T03/T09); write only what they cannot do.
2. Leads: list with channel chips (0 Email, 1 WhatsApp, 2 Website, 3 Referral, 4 Paid ads) and stages 0-6; card shows owner, channel icon, due, phone/email quick actions (mock snackbars, no url_launcher); detail extended with related activities and deals; action "Convert to deal" opens the deal form prefilled (lead, name, owner).
3. Sales activities: generic list with channel and lead; "Log activity" quick form (from a lead detail and from the list).
4. Wire `/sales/leads` and `/sales/sales-activities`. Tests: convert flow, quick log, ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; lead → activity → deal flow works.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T16: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T16` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
