# [CLIENT] Visible base tier upgrades

Owner: CLIENT
Priority: medium

## Goal
Make tycoon upgrades visibly apply on the player's plot.

## Acceptance criteria
- [x] `src/Client/controllers/BaseVisualController.luau` reads `GameState.baseUpgrades` and updates the local plot appearance.
- [x] `baseTier` adds walls/lights/platforms via built-in parts and materials; higher tiers visibly differ.
- [x] `extraDropper` increases visible dropper count; conveyor speed reads as faster belt animation.
- [x] No cash or rank authority on the client — purely cosmetic reflection of server state.

## Notes
Depends on 011. Server task 004 creates the authoritative plot geometry.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:51:25Z
Completed-by: PC2
Summary: Added BaseVisualController (tier walls/lights/roof/neon, dropper count, animated conveyor) with pure helpers and 3 tests.
