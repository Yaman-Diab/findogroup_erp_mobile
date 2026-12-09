# T04 — Navigation registry & router
Phase: 1 Foundation · Depends on: T03

## Start
1. `python tools/progress.py start T04` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Data-driven navigation: one registry feeds router, drawer, titles and tests. Adding a module/screen later = adding data.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T04): <step>"`, `python tools/progress.py note T04 "resume at step N+1"`)
1. `app/shell/module_registry.dart`: typed const `ModuleDef(key, icon, labelKey, items)` and `ModuleItemDef(key, path, labelKey, icon?, screenBuilder?, badgeKey?)`. Exactly the 4 modules / 33 items of docs/ai/MODULES.md (paths like `/workspace/my-dashboard`, `/sales/leads`). Icons via an `AppIcons` wrapper over Material rounded icons (swappable later).
2. Translation keys `nav.<module>` and `nav.<module>.<item>` in ar.json and en.json (Arabic labels from MODULES.md).
3. `app/router/app_router.dart`: go_router with ONE `ShellRoute` (builder = temporary `AppShell`: `AppBackground` + `AppPageHeader` with the current item title, no drawer yet); one `GoRoute` per registry item that renders `item.screenBuilder` or `PlaceholderPage` (EmptyState with the item name); `/` redirects to the first item; error page; `/gallery` route only in debug (outside the shell); `route_policies.dart` placeholder (`RoutePolicy.canOpen(entityKey)` returns true).
4. Utility `currentModuleAndItem(location)` used later by the drawer and header.
5. Tests: registry invariants (4 modules, 33 items, unique keys and paths, every label key exists in ar and en), router test (every path shows its header title), unknown route shows the error page.

## Acceptance
- `tools/check` PASS; navigating to all 33 paths works and shows the right title.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T04: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T04` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
