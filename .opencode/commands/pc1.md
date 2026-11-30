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

## Free subagents (allowed)

You may spawn free child subagents (`explore` / `general`) whenever a step benefits from isolation or parallel work — for example reviewing your own diff, researching a Roblox API, writing tests, or exploring unfamiliar code. Use `subagent: true` where appropriate. Any subagent you spawn inherits your lane restrictions: explicitly tell it which files it may edit. Never spawn one for a trivial step, and never let it touch `src/Shared/**`, `src/Remotes/**`, `dashboard/pc2.json`, or any of PC2's files.

## Dashboard — update every step, no exceptions

`dashboard/pc1.json` is your status file. You are the only writer. Update it (overwrite the whole file):

- at the very start of every run — including when there is no task (phase `idle`),
- after each numbered step above (phases `pulling`, `claiming`, `implementing`, `linting`, `committing`, `pushing`, `done`),
- immediately on any error or blocker (phase `blocked` or `error`) **before** you stop.

Never skip an update, never batch them at the end, and never leave the previous run's status in place. Schema:

```json
{
  "device": "PC1",
  "role": "server",
  "updatedAt": "<UTC ISO-8601, e.g. 2026-11-30T12:34:56Z>",
  "phase": "implementing",
  "currentTask": "[SERVER] Short title or null",
  "lastAction": "One sentence about what just happened",
  "lastCommit": "<short sha> or null",
  "blocked": false,
  "error": null,
  "events": [
    { "ts": "<UTC ISO-8601>", "phase": "claiming", "message": "Claimed [SERVER] ..." }
  ]
}
```

Keep `events` to the most recent 50 entries (newest last). `updatedAt` must change on every write, even a heartbeat. Commit the status file together with the related work; before pushing run `git pull --ff-only origin main` once and retry once if rejected. A separate heartbeat automation may refresh only `updatedAt` and append a `heartbeat` event.

## Hard rules

- Never commit `.env`, credentials, tokens, `.rbxl`, or `.rbxlx`.
- Never overwrite another device's in-progress task.
- If you cannot finish, leave the task in-progress with a `Blocked:` reason, commit, push, and report.
- Keep changes small and reviewable.
