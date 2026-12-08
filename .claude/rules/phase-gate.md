# Phase gate and guard rails

1. Before doing anything, read `STATUS.md`. It states the current phase and what is allowed.
2. **Phase 1 (Foundation) was approved by the user on 2026-12-08** ("تمام ابدأ", after the
   recommendation: approve the architecture, v1 = Phases 1–2 as the first pilot, start with the
   parts that need no server access). Flutter code, packages and edits to the scaffold are allowed
   **within Phase 1 scope** as listed in `STATUS.md`.
3. Still needs the user's explicit go-ahead: anything beyond Phase 1 scope (Phase 2 onward),
   changing the application id / bundle id, downloading fonts or other assets, adding Firebase,
   committing or pushing.
4. **UI only, mock data (user decision 2026-12-08):** do not call the live API or wire Dio yet.
   Build screens on mock data shaped like the real responses, behind repository interfaces. Real
   wiring (sign-in, catalog, records) needs the user's go-ahead and test accounts — never use real
   credentials on the live system, never modify anything on it.
5. The ERP repository is read-only reference material. Clone it to a temp folder; never push,
   never run migrations, never touch production data.
6. Docs are written in English; the user is answered in Arabic.
7. When a session ends or a milestone completes, update `STATUS.md` (what was done, what is next,
   open decisions) so the next session starts without re-reading the whole project.
