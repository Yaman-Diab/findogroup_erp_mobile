# T05 — Sidebar drawer (start edge)
Phase: 1 Foundation · Depends on: T04

## Start
1. `python tools/progress.py start T05` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Implement the web-like sidebar as a drawer that opens from the START edge: left in English, right in Arabic.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T05): <step>"`, `python tools/progress.py note T05 "resume at step N+1"`)
1. Follow the "Sidebar (drawer) spec" in DESIGN_TOKENS.md exactly: width min(320, 86%), warm gradient + glass overlay (blur allowed here), module pills with icon/label/chevron, accordion, sub-items with the thin vertical line, active item style, tap = `context.go` + close.
2. `SidebarCubit` (expandedModuleKey; auto-expands the module of the current route; one open at a time). Widgets: `AppSidebar`, `SidebarModuleTile`, `SidebarItemTile`, `SidebarFooter` (language toggle ar/en + app version).
3. Menu button in `AppPageHeader` opens the drawer (use `AlignmentDirectional`/`endDrawer` logic correctly so the drawer is on the start side in both languages).
4. Item badges: `NavBadgesCubit` fed by a `FakeCountsSource` (mock: 3 unread notifications, 2 approvals waiting) shown on "Notifications" and "My approvals" (T12 replaces the source with real computed counts).
5. Tests: open drawer, expand module, tap item → route + header title change, active item highlighted, only one module expanded, drawer on the LEFT in en and on the RIGHT in ar, layout matrix with the drawer open.

## Acceptance
- `tools/check` PASS; sidebar matches the spec in ar and en at 320/430 with text scale 1.3.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T05: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T05` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
