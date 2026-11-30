# [SERVER] Example: validate a purchase intent

> This is a sample only. Do not claim it. Copy it into `tasks/todo/` with a real title.

Owner: SERVER
Priority: example

## Goal
Server rejects purchase intents that are malformed or unaffordable.

## Acceptance criteria
- [ ] Validate the intent shape and amount against `src/Shared/config.luau`.
- [ ] Deduct currency only after all checks pass.
- [ ] Add a Lune test under `tests/server/`.
- [ ] `selene src/Server` and `lune run tests` pass.

## Notes
Uses the frozen `RequestPurchase` remote from `src/Shared/remotes.luau`. If that remote does not exist yet, create an `[INTEGRATOR]` task instead of editing the shared files.
