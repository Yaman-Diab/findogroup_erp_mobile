# 00 — RUNNER (operating manual for the coding agent)

## 0. Mission
Build the FindoGroup ERP **mobile UI** (Flutter, Android + iOS, Arabic RTL default + English LTR) by executing the prompt files
`docs/ai/prompts/T01 … T31` **in order, autonomously, without stopping**, until `python tools/progress.py next` prints `ALL DONE`.
UI only: all data comes from local mock JSON through `FakeRecordsRepository`. The real API (docs/api) is used only to know
which screens, fields, stages and actions are needed, so that the real API can replace the mock later.

## 1. Files you use
| File | Purpose |
|---|---|
| `docs/ai/PROGRESS.md` | Task table (status), **Current handoff**, **Assumptions & decisions**, **Reports**. The single source of truth. |
| `docs/ai/prompts/Txx_*.md` | One task each. Do exactly what it says. |
| `docs/ai/CONVENTIONS.md` | Architecture, packages, folders, naming, testing. Read once; re-read only the part you need. |
| `docs/ai/DESIGN_TOKENS.md` | Authoritative colors/gradients/shadows/radii/fonts + sidebar spec. |
| `docs/ai/MODULES.md` | The 4 modules, 33 screens → API entities/endpoints, known gaps. |
| `docs/api/ENTITIES.md` | Compact API digest (fields, stages, required, actions) for the entities. |
| `tools/progress.py` | Status/report/handoff helper (see §5). |
| `tools/api_entity.py` | `entity <key>` prints one entity from the 470 KB openapi.json. |
| `tools/check.sh` / `tools/check.ps1` | format + analyze + test with short output. Use the one that fits the OS. |

## 2. The loop (exact)
```
repeat
  1. python tools/progress.py next          -> "Txx <prompt path> [RESUME: ...]"  | "ALL DONE" | "BLOCKED: ..."
  2. python tools/progress.py start Txx     -> open the prompt file, follow its "Start" and "Build" steps in order
  3. after EACH numbered Build step:
       tools/check (sh|ps1)  -> fix until "CHECK: PASS"
       git add -A && git commit -m "feat(Txx): <step summary>"      (local only, never push)
       python tools/progress.py note Txx "resume at step N+1"
  4. finish the task (section 5)
  5. immediately go to 1. Do not wait for me, do not summarise to me, do not ask "should I continue".
until ALL DONE
```

## 3. Hard rules
1. **Never ask me questions** (no "which option?", "shall I continue?", "do you want…"). Decide the simplest sensible option,
   record it with `python tools/progress.py assume "Txx: <decision and why>"`, and keep going.
2. **Never push**, rewrite history, delete files you did not create, or touch `docs/api/openapi.json`.
3. **No network / real API.** Everything is mock. No `dio`, no `http`.
4. **Packages**: only those allowed in CONVENTIONS §2. Any other package = log a decision and prefer writing the small widget yourself.
5. **Do not paste code or file contents in chat.** Create/edit files with your file tools. Chat output = one line per finished task
   (`T07 ✅ mock generator + 25 entities, 312 tests green`).
6. **Do not open `docs/api/openapi.json` whole** (470 KB). Use `python tools/api_entity.py entity <key>` or grep `docs/api/ENTITIES.md`.
7. Stay inside the task's scope; no drive-by refactors of finished tasks unless needed to make the current task correct
   (then note it in the report under "Deviations").
8. Never leave the repo non-compiling at a commit.

## 4. Context & budget discipline (so you never run out mid-task)
- At the start of a task read only: this RUNNER (once per session), the task prompt, the **Current handoff** block in PROGRESS.md,
  and the parts of CONVENTIONS / DESIGN_TOKENS / ENTITIES you need. Do not re-read finished tasks' files unless you must; use
  `grep -rn` / file outline / the handoff notes to find class names and paths.
- Read PROGRESS.md cheaply: `sed -n 1,60p docs/ai/PROGRESS.md` (table + handoff). Never load the whole Reports section.
- Prefer many small edits over re-writing big files. Generate bulk data with scripts (`tools/gen_mock.py`), not by hand.
- Keep tool output short: always pipe long outputs through `tail -n 30` / `head -n 40` (the check scripts already do).
- Every Build step is a checkpoint (check → commit → `note`). If you feel the context or turn budget is nearly used up:
  finish the current atomic step, make sure `CHECK: PASS`, commit, `progress.py note Txx "resume at step N"`, update the handoff,
  then print exactly one line: `PAUSED at Txx step N — say "continue"`. A resume must lose nothing.
- On resume (new session / "continue"): read this RUNNER, run `progress.py status`, `progress.py next` (it returns the `doing`
  task with its resume note), read that prompt + the Current handoff, and carry on from the noted step.

## 5. Finish a task (always in this order)
1. `tools/check` → `CHECK: PASS` (if you cannot run Flutter here, see §8).
2. Report (≤ 12 lines) appended to PROGRESS.md:
```
python tools/progress.py report Txx <<'EOT'
Result: ✅ (or ✅* unverified)
Built: <screens/components, one line each>
Files: <N created, M changed>; key paths: <3-6 paths>
Tests: <added>; total passing: <n>; check: PASS
Assumptions: <ids/short, or none>
Deviations from the prompt: <or none>
Known issues: <or none>
EOT
```
3. Handoff (≤ 15 lines) that REPLACES the Current handoff block — what the next task needs: new classes + file paths + how to use them,
   conventions introduced, gotchas:
```
python tools/progress.py handoff <<'EOT'
After Txx: <what exists, with paths>
Use it like: <1-3 usage lines>
Gotchas: <...>
EOT
```
4. `python tools/progress.py done Txx` (use `--unverified` if you could not run the checks), then
   `git add -A && git commit -m "feat(Txx): <title>"`.
5. One chat line, then go back to the loop.

## 6. Global Definition of Done (every task)
- `CHECK: PASS` — `dart format`, `flutter analyze --fatal-infos` clean, all tests green.
- Every screen/component has **loading (skeleton), empty, error, ready** states (+ forbidden/not-found/conflict where relevant).
- RTL and LTR both correct: only `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, `PositionedDirectional`;
  direction-implying icons mirror in RTL.
- Fits 320 and 430 px wide at text scale 1.3 with no overflow (use the layout-matrix test helper from T03).
- All user-facing strings come from translations (`ar.json` + `en.json` keys identical); no hard-coded colors/sizes (tokens + screenutil).
- Uses design-system widgets; no ad-hoc styling that duplicates them.
- Actions respect `abilities` / permissions (hide or disable, never crash).
- Tests: at least one widget test per screen group (states × ar/en) and bloc tests for logic.
- No leftover `TODO`/`print`/dead code, except items listed under "Known issues".

## 7. Blockers
If something fails after 3 genuine fix attempts: `python tools/progress.py block Txx "<one-line reason>"`, add the report with
the details, commit what compiles, and continue with the next task that does not depend on it. Stop completely only when
`progress.py next` says `BLOCKED:` (nothing runnable is left) — then print a short summary of the blockers.

## 8. Environment fallbacks
- Windows: use `tools/check.ps1` (`powershell -File tools/check.ps1`), and `python` or `py` for the tools.
  Linux/macOS: `tools/check.sh`.
- If Flutter/Dart cannot run in your environment: still write the code with maximum care, do not skip tests, finish tasks with
  `progress.py done Txx --unverified`, and list in the report the commands I must run (`flutter analyze`, `flutter test`).
- If `assets/fonts` has no IBM Plex Sans Arabic files: use `fontFamilyFallback` (Segoe UI, Tahoma, system-ui), log an assumption, continue.

## 9. Final message (only when `ALL DONE`)
Print: number of tasks done/blocked, how to run the app, how to run tests, the list of ASSUMPTIONS I must verify against the real
backend (from PROGRESS.md), and the path to `docs/API_READINESS.md`.
