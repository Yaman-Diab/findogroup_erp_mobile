# AGENTS.md — read this first

This project (FindoGroup ERP mobile UI, Flutter, UI-only with mock data) is built **autonomously** from task prompts.

1. Read `docs/ai/00_RUNNER.md` completely. It is your operating manual and overrides your default habits.
2. Run `python tools/progress.py next`, execute that task's prompt file, then continue with the next one — all the way to `ALL DONE`.
3. Never ask for confirmation between tasks. Never push to a remote. Never read `docs/api/openapi.json` whole (use `tools/api_entity.py`).

If this session is a resume (you lost context), do exactly the same: `python tools/progress.py status` then `next`.
