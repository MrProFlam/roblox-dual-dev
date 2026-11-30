# Task queue

One markdown file per task in `tasks/todo/`. The title must start with an owner tag:

- `[SERVER]` — claimed only by PC1
- `[CLIENT]` — claimed only by PC2
- `[INTEGRATOR]` — created by an agent for the human; never auto-claimed

## Template

```md
# [SERVER] Short title

Owner: SERVER
Priority: normal

## Goal
What should exist when this is done.

## Acceptance criteria
- [ ] ...
- [ ] `selene src/Server` passes

## Notes
Any contract assumptions.
```

## Lifecycle

`tasks/todo/` -> `tasks/in-progress/` (agent appends `Claimed-by` and `Claimed-at`) -> `tasks/done/` (agent appends `Completed-by` and a one-line summary).

Never edit another device's claimed task. If blocked, leave the file in `tasks/in-progress/` with a `Blocked:` line instead of forcing it to done.

See `tasks/examples/` for a sample task.
