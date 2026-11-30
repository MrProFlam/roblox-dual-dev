# Roblox Dual-PC — shared agent rules

This project is split across two PCs and two AI agents. Read this before doing anything.

## Hard rules

- **Own your lane.** PC1 edits only `src/Server/**` and `tests/server/**`. PC2 edits only `src/Client/**`, `src/Gui/**`, and `tests/client/**`. Never edit the other side's files.
- **Shared files are frozen.** `src/Shared/**`, `src/Remotes/**`, `default.project.json`, and `SPEC.md` are integrator-owned. If you need a change there, create a `tasks/todo/[INTEGRATOR] ...` file describing it and stop — do not edit them yourself.
- **Server is authoritative.** The server validates every client intent: type, range, distance, cooldown, and current state. Clients send intents only and never decide money, damage, inventory, spawns, or purchases.
- **One task per run.** Claim exactly one task, finish it, push it, and stop.
- **Pull before, push after.** Run `git pull --ff-only origin main` before claiming. Never pull while you have uncommitted work. Push before reporting done.
- **Lint gates the commit.** `selene` and `stylua --check` must pass on your files before you commit. Add Lune tests for logic that can be tested.
- **Never commit secrets or binaries.** No `.env`, tokens, credentials, `.rbxl`, or `.rbxlx`. See `.gitignore`.
- **Report blockers.** If stuck, leave the task in `tasks/in-progress/` with a `Blocked:` line, commit, push, and explain.
- **Dashboard is mandatory.** PC1 writes only `dashboard/pc1.json`; PC2 writes only `dashboard/pc2.json`. Update at the start of every run, after every loop step, and on any error/blocker *before* stopping. Never skip or batch updates.
- **Free subagents are allowed.** Child agents may be used for isolation or parallel work, but they inherit these exact lane restrictions and must never edit shared, dashboard-other-PC, or other-lane files.

## Conventions

- `*.server.lua` becomes a Script, `*.client.lua` a LocalScript, `*.lua` a ModuleScript under Rojo.
- No external assets or model IDs unless `SPEC.md` says otherwise. Prefer built-in instances and procedural animation.
- Keep modules small and side-effect free so they can be unit tested with Lune.
- Commit messages: `feat(server): ...`, `fix(client): ...`, `test(server): ...`, `chore: ...`.

## Commands (run from the project root)

- `rojo serve` — sync into an open Roblox Studio place
- `selene src` — lint Luau sources
- `lune run tests` — run the test suite
- `stylua src tests` — format sources
