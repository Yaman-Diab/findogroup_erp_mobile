# T03 — Core widgets & gallery
Phase: 1 Foundation · Depends on: T02

## Start
1. `python tools/progress.py start T03` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Build the shared design-system widgets and a gallery page that shows all of them in all states.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T03): <step>"`, `python tools/progress.py note T03 "resume at step N+1"`)
1. Widgets (one file each, in `core/design_system/widgets`): `GlassCard`, `AppButton` (primary navy, accent ember, ghost, danger; sizes; loading; disabled; leading icon), `AppIconButton`, `AppTextField` (+ multiline `AppTextArea`, label, helper, error, prefix/suffix), `AppSearchField`, `StageBadge` + `StageTone`, `FilterChipsRow` (horizontally scrollable, selected = navy), `AppSegmentedControl`, `AppListTile`, `SectionHeader`, `StatTile`, `EmptyState`, `ErrorState` (retry), `SkeletonBox`/`SkeletonList` (pulse animation, no shimmer package), `AppPageHeader` (leading slot for the menu button, title, subtitle, actions), `AppAvatar` (initials), `AppProgressBar`, `AppProgressRing`, `showAppToast`, `showConfirmDialog`, `showAppBottomSheet` (blur + handle).
2. Test helper `test/helpers/pump_layout_matrix.dart`: pumps a widget at 320x640 and 430x932, text scale 1.0 and 1.3, locales ar and en, and fails on any overflow/exception. Provide `pumpApp()` too.
3. `GalleryPage` (core/design_system/gallery) showing every widget and state (including error/empty/loading/disabled). It is routed in T04 (debug only).
4. Tests: widget test per widget through the layout matrix; StageBadge tone test.

## Acceptance
- `tools/check` PASS; every widget passes the layout matrix in ar and en.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T03: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T03` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
