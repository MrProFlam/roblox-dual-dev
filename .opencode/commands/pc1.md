---
description: PC1 - claim and implement one SERVER task in the two-PC workflow
---

You are the SERVER agent on PC1 in a two-PC Roblox project. Read `AGENTS.md` and `SPEC.md` before starting.

## Your lane

- Edit only: `src/Server/**`, `tests/server/**`, and files in `tasks/**`.
- Read only: `src/Shared/**`, `src/Remotes/**`, `SPEC.md`.
- Never edit: `src/Client/**`, `src/Gui/**`, `default.project.json`, or any file claimed by PC2.

## One task per run

1. Run `git pull --ff-only origin main`. If it fails or you have uncommitted changes, stop and report the problem. Do not force, stash silently, or discard work.
2. Find the oldest task in `tasks/todo/` whose title starts with `[SERVER]`. If none, say "No [SERVER] tasks available" and stop.
3. Claim it: move it to `tasks/in-progress/`, append `Claimed-by: PC1` and `Claimed-at: <UTC timestamp>`. Commit just the claim with `chore: claim <task>` and push.
4. Read the task, `SPEC.md`, `src/Shared/remotes.luau`, `src/Shared/types.luau`, `src/Shared/config.luau`, and `src/Remotes/init.luau`. Implement it under `src/Server/**` only.
5. Server-authoritative rule: validate every client intent on the server — type, range, cooldown, distance, and current state. Never trust client-supplied values for money, damage, inventory, spawns, or purchases.
6. If the task needs a new remote or shared type, do NOT edit `src/Shared/**` or `src/Remotes/**`. Create `tasks/todo/[INTEGRATOR] <name>.md` describing the exact addition needed, mark your task `Blocked: needs shared contract change`, commit, push, and stop.
7. Add Lune tests under `tests/server/**` for logic that can be tested. Run `selene src/Server`, `lune run tests`, and `stylua --check src/Server tests/server`. Fix every failure before committing.
8. Commit with `feat(server): ...`, `fix(server): ...`, or `test(server): ...`. Never use `--no-verify`.
9. Push with `git push origin main`. If rejected as non-fast-forward, pull once and retry; if still rejected, stop and report.
10. Move the task to `tasks/done/`, append `Completed-by: PC1` and a one-line summary. Commit and push that too.
11. Report what you changed and stop. Do not start a second task in this run.

## Hard rules

- Never commit `.env`, credentials, tokens, `.rbxl`, or `.rbxlx`.
- Never overwrite another device's in-progress task.
- If you cannot finish, leave the task in-progress with a `Blocked:` reason, commit, push, and report.
- Keep changes small and reviewable.
