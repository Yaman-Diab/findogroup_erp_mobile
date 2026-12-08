# Phase gate and guard rails

1. Before doing anything, read `STATUS.md`. If the current phase is "awaiting approval", do not
   write Flutter code, add packages, or edit files outside `docs/`, `STATUS.md`, `CLAUDE.md` and
   `.claude/`.
2. The Flutter project scaffold (`lib/`, `android/`, `ios/`, `pubspec.yaml`, …) is untouched until
   the user approves Phase 1 in their own words.
3. The ERP repository is read-only reference material. Clone it to a temp folder; never push,
   never run migrations, never touch production data.
4. Docs are written in English; the user is answered in Arabic.
5. When a session ends or a milestone completes, update `STATUS.md` (what was done, what is next,
   open decisions) so the next session starts without re-reading the whole project.
