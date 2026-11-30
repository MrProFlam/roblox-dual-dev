# Shared contract — integrator-owned

Files in this folder are frozen for both `/pc1` and `/pc2` runs.

- `remotes.luau` — canonical remote names
- `types.luau` — shared Luau types
- `config.luau` — balance and tuning constants

If an agent needs a change here, it must create a `tasks/todo/[INTEGRATOR] ...` file and stop. The integrator edits these files, commits, and pushes; then the blocked task can continue.
