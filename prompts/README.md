# Agent prompts

Two OpenCode commands are installed in `.opencode/commands/` and are shared by the repo:

| Command | Run on | Domain |
| --- | --- | --- |
| `/pc1` | PC1 | `src/Server/**`, `tests/server/**` |
| `/pc2` | PC2 | `src/Client/**`, `src/Gui/**`, `tests/client/**` |

Each run handles **exactly one task**: pull -> claim -> implement -> lint/test -> commit -> push -> done -> stop. If there is no task for that device, the agent reports that and stops.

## Making them continuous

On each PC, create an OpenCode automation:

- **Trigger:** cron, for example `*/10 * * * *` (every 10 minutes), or an interval like `10 minutes`
- **Action:** prompt `/pc1` on PC1, `/pc2` on PC2

Because a run stops when no matching task exists, an idle schedule is harmless. You control throughput by adding tasks, not by running more agents.

The automation still uses that PC's own account quota. It schedules work; it does not create extra allowance.

## Before the first run

1. Fill in `SPEC.md` with the game idea and assign every system to SERVER or CLIENT.
2. As integrator, define the contract in `src/Shared/remotes.luau`, `src/Shared/types.luau`, `src/Shared/config.luau`, and `src/Remotes/init.luau`, then treat it as frozen.
3. Write tasks into `tasks/todo/` using the format in `tasks/README.md`.
4. Verify the toolchain on both PCs: `selene src`, `lune run tests`, `stylua --check src tests`, `rojo serve`.

## Keeping the two PCs in sync

- Pull before a task, push after it. Never pull mid-task.
- If a push is rejected as non-fast-forward, pull once and retry. If it still fails, stop and report — don't force.
- Never edit another device's claimed task in `tasks/in-progress/`.
