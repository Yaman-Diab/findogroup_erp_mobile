# T30 — Cross-module QA & hardening
Phase: 7 Finish · Depends on: T12, T13, T14, T15, T16, T17, T18, T19, T20, T21, T22, T23, T24, T25, T26, T27, T28, T29

## Start
1. `python tools/progress.py start T30` (the file you are reading is the task; if you are resuming, continue from the step in the task's Note).
2. Read (only what you need): `docs/ai/00_RUNNER.md` rules, the **Current handoff** in `docs/ai/PROGRESS.md`, `docs/ai/CONVENTIONS.md`, `docs/ai/DESIGN_TOKENS.md`.

## Goal
Prove that every screen meets the Definition of Done and polish inconsistencies.

## Build (do in order; after EACH step: `tools/check` → PASS, `git commit -m "feat(T30): <step>"`, `python tools/progress.py note T30 "resume at step N+1"`)
1. Add `test/app/all_screens_matrix_test.dart` iterating the registry: every one of the 33 screens renders in ar and en at 320 and 430 with text scale 1.3 in states ready / empty / error (use `MockBehavior`); no overflow, no exceptions.
2. Audit and fix: back-navigation behavior, deep links, consistent empty/error wording, semantic labels, tap targets >= 44 px, drawer behavior with deep routes, no `BackdropFilter` inside lists, `const` and `ListView.builder` usage, unused code, TODOs, translation parity.
3. Run the whole suite; write `docs/ai/QA_REPORT.md` (screen × check table, issues fixed, remaining issues).

## Acceptance
- `tools/check` PASS; matrix test covers all 33 screens; QA_REPORT.md written.
- Global Definition of Done (RUNNER §6) holds: states (loading/empty/error/ready), RTL+LTR, 320/430 at text scale 1.3, translations in ar+en, tokens only, abilities respected.
- Log every guess: `python tools/progress.py assume "T30: <decision and why>"`.

## Finish
Follow RUNNER §5 exactly (check → report → handoff → `progress.py done T30` → commit), print ONE line, then run `python tools/progress.py next` and continue with no pause.
