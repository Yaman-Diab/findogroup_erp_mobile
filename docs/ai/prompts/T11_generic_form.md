# T11 — Generic record form
Phase: 2 Generic engine · Depends on: T09, T10

## Start
1. `python tools/progress.py start T11` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity leads` · `python tools/api_entity.py entity deals` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
A reusable create/edit form auto-built from `EntityConfig`.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T11): <step>"`, `python tools/progress.py note T11 "resume at step N+1"`)
1. `RecordFormCubit` (create/edit, dirty tracking, submitting, validation, server-style 422 field errors mapped to fields, 409 conflict state with "Reload and reapply").
2. `RecordFormPage(entity, id?)` at `/r/:entity/new` (before `/:id` in route order) and `/r/:entity/:id/edit`. Fields by type: text, area, number, money, percent, date, time, enum (bottom sheet), relation picker, attachment, line items, email, phone, link. Grouped sections, sticky Save/Cancel bar, unsaved-changes confirm on back, success toast, navigate to detail.
3. Validation: required from config; email/phone formats; number ranges (probability 0-100, progress 0-100); end date >= start date for (date,end) pairs; hours 0-24. Prefill via `extra` (e.g. client id).
4. Mock hook: a magic value (e.g. name `FAIL422`) makes the fake repo return a validation error so the UI path is testable.
5. Tests: validation, create appears in list, edit with lock_version conflict, 422 mapping, back-confirm, ar/en, 320 width.

## Acceptance
- `tools/check` PASS; creating and editing a lead and a deal works end-to-end on mock data.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T11: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T11` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
