# [CLIENT] Ability input controller (keys 1–4 and U)

Owner: CLIENT
Priority: high

## Goal
Translate keyboard input into remote intents and local cooldown tracking.

## Acceptance criteria
- [x] `src/Client/controllers/InputController.luau` maps 1=Punch, 2=Slot1, 3=Slot2, 4=Ultimate, U=upgrade menu toggle.
- [x] Sends `UseAbility` with `{ slot, target?, aim? }` from `Mouse.Target` / raycast aim; no damage values.
- [x] Tracks local cooldown timestamps from `Config` and `src/Shared/heroes.luau` for HUD overlays; server remains authoritative.
- [x] Ignores input while hero select or upgrade menu is open and during `Dead` phase.

## Notes
Depends on 011. Keep cooldown math in a pure helper for tests.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:26:06Z
Completed-by: PC2
Summary: Added InputController (keys 1-4, U toggle, gating, intent-only UseAbility) with pure cooldown helpers and 3 new tests.
