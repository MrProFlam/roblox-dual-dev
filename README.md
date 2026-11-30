# Roblox Dual-PC Development Workflow

A game-agnostic Rojo project designed for two PCs, each with its own AI agent, working in parallel and syncing through GitHub.

**Game concept:** solo-player, PvE, R15-only Superhero Tycoon. Full design, hero roster, formulas, and acceptance criteria are in `SPEC.md`. The shared contract in `src/Shared/**` and `src/Remotes/**` is frozen — build against it, don't edit it.

## Ownership map

| Device | Agent command | Owns | Reads only |
| --- | --- | --- | --- |
| PC1 (server) | `/pc1` | `src/Server/**`, `tests/server/**` | `src/Shared/**`, `SPEC.md` |
| PC2 (client) | `/pc2` | `src/Client/**`, `src/Gui/**`, `tests/client/**` | `src/Shared/**`, `SPEC.md` |
| Integrator (you) | manual | `default.project.json`, `src/Shared/**`, `src/Remotes/**`, `SPEC.md` | everything |
| PC1 status | `/pc1` | `dashboard/pc1.json` | — |
| PC2 status | `/pc2` | `dashboard/pc2.json` | — |

The two agents never edit the same files. The server/client contract lives in `src/Shared` and `src/Remotes` and is **frozen** until you change it as integrator.

## How the two PCs collaborate

GitHub is the middleman. Nothing syncs live.

1. Both PCs clone this repo and have a full local copy.
2. Each agent pulls from `origin/main`, claims a task tagged `[SERVER]` or `[CLIENT]`, implements it, lints, commits, and pushes.
3. The other PC sees those changes only when it runs `git pull`.
4. At integration time you pull both sides, sync into Roblox Studio with Rojo, and playtest.

**Rules:** pull before starting a task, push when finished, never pull mid-task, never edit another device's claimed task.

## First-time setup on each PC

```sh
git clone <repo-url>
cd roblox-dual-dev
```

Install the Luau tools (same folder as the other Roblox project):

- Rojo CLI + the Rojo Studio plugin
- `selene`, `stylua`, `lune` in `%LOCALAPPDATA%\RobloxTools\bin`

Verify:

```sh
rojo serve     # connect Roblox Studio to this project
selene src
lune run tests
stylua --check src tests
```

## Running an agent

On PC1, in OpenCode: `/pc1`
On PC2, in OpenCode: `/pc2`

Each run handles exactly **one** task. To make it continuous, set up an OpenCode automation on each PC with a cron trigger (for example every 10 minutes) whose prompt is simply `/pc1` or `/pc2`. See `prompts/README.md`.

Both agents are explicitly allowed to spawn free child subagents for work that benefits from isolation (diff review, API research, test writing, exploration). Subagents inherit the same lane restrictions.

## Live dashboard (view both agents from PC1)

Open `dashboard/index.html` in a browser on PC1. It refreshes every 5 seconds and shows both agents' phase, current task, last action, last commit, and a rolling activity feed. PC1 reads its own status locally; PC2's status comes from GitHub. Cards turn STALE after 15 minutes without an update. See `dashboard/README.md`.

## Task flow

Tasks live in `tasks/todo/`. A task file starts with `[SERVER]` or `[CLIENT]` so only the owning agent claims it. Claimed tasks move to `tasks/in-progress/`; finished tasks move to `tasks/done/`. See `tasks/README.md` for the format and `tasks/examples/` for a sample.

If an agent needs a new remote or shared type, it must not edit `src/Shared/**` — it creates an `[INTEGRATOR]` task instead and stops. You then update the contract and the blocked task can continue.

## Integration

1. `git pull --ff-only origin main` on the integrator machine.
2. Run `selene src`, `lune run tests`, `stylua --check src tests`.
3. `rojo serve` and connect Studio, then playtest the combined game.
4. Commit and push any shared-contract changes.
