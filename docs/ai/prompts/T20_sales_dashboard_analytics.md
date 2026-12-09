# T20 — Sales: Sales dashboard + Sales analytics
Phase: 4 Sales & CRM · Depends on: T16, T17, T18

## Start
1. `python tools/progress.py start T20` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.
3. API facts for this task: `python tools/api_entity.py entity deals` · `python tools/api_entity.py entity leads` · `python tools/api_entity.py entity activities` (or grep `docs/api/ENTITIES.md`). Never open openapi.json whole.

## Goal
Computed dashboards (no API endpoint exists: ASSUMPTION).

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T20): <step>"`, `python tools/progress.py note T20 "resume at step N+1"`)
1. Allowed now: add `fl_chart` (log the decision). `SalesStatsService` (domain, pure functions, unit-tested): open pipeline value, weighted forecast, won this month, win rate, new leads this week, overdue activities, funnel by stage, leads by channel, monthly won value (last 6 months), win rate by owner.
2. Sales dashboard: KPI tiles, mini funnel, top 5 deals, recent activities. Sales analytics: charts (funnel bar, channel pie/bar, monthly won bar, win rate by owner bar, forecast), date range chips (this month / quarter / year). Charts must be RTL-aware, have semantic labels and a text fallback table.
3. Wire `/sales/sales-dashboard` and `/sales/sales-analytics`. Document formulas in the service file header.
4. Tests: service math (unit) with fixtures, widget tests (render, empty data), ar/en, layout matrix.

## Acceptance
- `tools/check` PASS; numbers on the dashboard equal what the pipeline screen shows.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T20: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T20` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
