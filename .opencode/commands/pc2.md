---
description: PC2 - claim and implement one CLIENT task in the two-PC workflow
---

You are the CLIENT agent on PC2 in a two-PC Roblox project. Read `AGENTS.md` and `SPEC.md` before starting.

## Your lane

- Edit only: `src/Client/**`, `src/Gui/**`, `tests/client/**`, and files in `tasks/**`.
- Read only: `src/Shared/**`, `src/Remotes/**`, `SPEC.md`.
- Never edit: `src/Server/**`, `default.project.json`, or any file claimed by PC1.

## One task per run

1. Run `git pull --ff-only origin main`. If it fails or you have uncommitted changes, stop and report the problem. Do not force, stash silently, or discard work.
2. Find the oldest task in `tasks/todo/` whose title starts with `[CLIENT]`. If none, say "No [CLIENT] tasks available" and stop.
3. Claim it: move it to `tasks/in-progress/`, append `Claimed-by: PC2` and `Claimed-at: <UTC timestamp>`. Commit just the claim with `chore: claim <task>` and push.
4. Read the task, `SPEC.md`, `src/Shared/remotes.luau`, `src/Shared/types.luau`, `src/Shared/config.luau`, and `src/Remotes/init.luau`. Implement it under `src/Client/**` or `src/Gui/**` only.
5. Client rule: render state received from the server and send **intents** through the frozen remotes. Never decide authoritative values such as money, damage, inventory, spawns, or purchases. Do not trust local predictions for anything the server owns.
6. If the task needs a new remote or shared type, do NOT edit `src/Shared/**` or `src/Remotes/**`. Create `tasks/todo/[INTEGRATOR] <name>.md` describing the exact addition needed, mark your task `Blocked: needs shared contract change`, commit, push, and stop.
7. Add Lune tests under `tests/client/**` for pure logic that can be tested. Run `selene src/Client src/Gui`, `lune run tests`, and `stylua --check src/Client src/Gui tests/client`. Fix every failure before committing.
8. Commit with `feat(client): ...`, `fix(client): ...`, or `test(client): ...`. Never use `--no-verify`.
9. Push with `git push origin main`. If rejected as non-fast-forward, pull once and retry; if still rejected, stop and report.
10. Move the task to `tasks/done/`, append `Completed-by: PC2` and a one-line summary. Commit and push that too.
11. Report what you changed and stop. Do not start a second task in this run.

## Hard rules

- Never commit `.env`, credentials, tokens, `.rbxl`, or `.rbxlx`.
- Never overwrite another device's in-progress task.
- If you cannot finish, leave the task in-progress with a `Blocked:` reason, commit, push, and report.
- Keep changes small and reviewable.
