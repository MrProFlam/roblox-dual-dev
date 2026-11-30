# Agent prompts

Two OpenCode commands are installed in `.opencode/commands/` and are shared by the repo:

| Command | Run on | Domain | Status file |
| --- | --- | --- | --- |
| `/pc1` | PC1 | `src/Server/**`, `tests/server/**` | `dashboard/pc1.json` |
| `/pc2` | PC2 | `src/Client/**`, `src/Gui/**`, `tests/client/**` | `dashboard/pc2.json` |

Each run handles **exactly one task**: pull -> claim -> implement -> lint/test -> commit -> push -> done -> stop. If there is no task for that device, the agent reports that and stops.

## Free subagents

Both commands explicitly allow spawning free child subagents (`explore` / `general`) for work that benefits from isolation or parallel work — diff review, API research, writing tests, exploring unfamiliar code. Any subagent inherits the parent's lane restrictions. The integrator's files (`src/Shared/**`, `src/Remotes/**`, `default.project.json`, `SPEC.md`) and the other PC's lane/status file are off limits.

## Dashboard — mandatory updates

Each agent owns only its own status JSON and must rewrite it:

- at the **start of every run**, including "no task available" (`idle`),
- after **every** step of the loop (pull, claim, implement, lint, commit, push, done),
- on **any** error or blocker (`blocked` / `error`) **before** stopping.

No skipped or batched updates. Status commits are small and travel with the related work. A separate heartbeat automation on each PC refreshes `updatedAt` while idle. View both agents from PC1 by opening `dashboard/index.html`.

## Making them continuous

On each PC, create an OpenCode automation:

- **Worker trigger:** cron, e.g. `*/10 * * * *`, action prompt `/pc1` or `/pc2`.
- **Heartbeat trigger:** cron, e.g. `*/5 * * * *`, action prompt: "Refresh `dashboard/pc1.json` (or `pc2.json`): set `updatedAt` to now, set phase to `idle` if no task is claimed, append a `heartbeat` event, commit and push. Do not change any other file."

Because a run stops when no matching task exists, an idle worker schedule is harmless. You control throughput by adding tasks, not by running more agents.

Automation still uses each PC's own account quota. It schedules work; it does not create extra allowance.

## Setup status

- [x] Game spec written in `SPEC.md`
- [x] Frozen shared contract: `src/Shared/**`, `src/Remotes/**`
- [x] First task backlog in `tasks/todo/` (10 server, 9 client)
- [x] Dashboard files and viewer in `dashboard/`
- [ ] Install Rojo + Luau tools on PC1 and PC2
- [ ] Clone the repo on PC2
- [ ] Create the worker and heartbeat automations on both PCs

## Keeping the two PCs in sync

- Pull before a task, push after it. Never pull mid-task.
- If a push is rejected as non-fast-forward, pull once and retry. If it still fails, stop and report — don't force.
- Never edit another device's claimed task or status file.
- If a task needs a contract change, create `tasks/todo/[INTEGRATOR] ...` and stop — do not edit shared files.
