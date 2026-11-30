# [CLIENT] HUD: health, cash, wave, timer, level, skill bar

Owner: CLIENT
Priority: high

## Goal
A persistent HUD rendering all values from `GameState`.

## Acceptance criteria
- [x] `src/Gui/HudGui.luau` shows health bar, cash counter, wave number, countdown to next wave, hero level, and `unlockedSlots`.
- [x] Skill bar with four slots (1–4): Punch always, Slot1/2/Ultimate shown as locked until `unlockedSlots` allows them.
- [x] Cooldown overlays driven by local input controller state; no authoritative values computed here.
- [x] Prep countdown displays minutes:seconds and a clear label when a wave is incoming or stacking.

## Notes
Depends on 011. Pure formatting helpers go in `src/Client/util/format.luau` and get Lune tests.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:06:01Z
Completed-by: PC2
Summary: Added HudGui (health, cash, wave, timer, level, skill slots with cooldown overlays) plus pure format helpers and 5 new tests.
