# T02 — Design tokens & theme
Phase: 1 Foundation · Depends on: T01

## Start
1. `python tools/progress.py start T02` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Implement the ERP visual identity exactly as in DESIGN_TOKENS.md.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T02): <step>"`, `python tools/progress.py note T02 "resume at step N+1"`)
1. Read docs/ai/DESIGN_TOKENS.md. Create `core/design_system/tokens`: `AppColors` (ThemeExtension, every color token with the CONVERTED 0xAARRGGBB values), `AppGradients` (innerGlass, fieldGlass, raisedGlass, pageBackground stack), `AppShadows` (+ helper that adds the inset top highlight), `AppRadius`, `AppSpacing`, `AppTextStyles` (body, bodyStrong, small, caption, button, h1, h2, h3), `AppMotion`; context extensions `context.colors`, `context.texts`, `context.spacing`.
2. `core/design_system/theme/AppTheme.light()`: ColorScheme from tokens, TextTheme (font family + fallback), input decoration (pill, glass), elevated/outlined/text buttons, card, bottom sheet (rounded top, backdrop), dialog, snackbar, drawer, divider, chip, tooltip, directional page transitions.
3. `AppBackground` widget (page gradient stack, physical Alignment) used by the shell.
4. Tests: unit test that each token equals the expected ARGB (at least the 15 alpha tokens: surface2, surface3, hover, chip, glass, rim, line, lineStrong, backdrop, emberSoft, harborSoft, okSoft, warnSoft, badSoft, violetSoft); theme smoke test (font family applied); a test that fails if any `Color(0x` / `Colors.` literal appears in `lib/` outside `core/design_system/tokens` (allow `Colors.transparent`).

## Acceptance
- `tools/check` PASS. No raw colors outside tokens (enforced by test).
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T02: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T02` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
