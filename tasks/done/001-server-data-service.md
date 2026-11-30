# [SERVER] DataService: DataStore load/save with safe defaults

Owner: SERVER
Priority: high

## Goal
A `src/Server/services/DataService.luau` module that loads and saves `PlayerData` for each player with `pcall`, safe defaults, and throttled writes.

## Acceptance criteria
- [ ] `Load(player)` returns a full `PlayerData` (types.luau) with defaults: no hero, 0 cash, level 1, empty upgrade tables, 0 unlocked slots, highestWave 0.
- [ ] `Save(player, data)` uses `pcall` and never throws to the caller; failed saves are logged with `warn`.
- [ ] Writes are throttled (e.g. at most once every 10s per player) and a final save happens on `PlayerRemoving`.
- [ ] `RequestReset` remote handler clears the store for that player and returns defaults (dev/test only).
- [ ] `tests/server/data-service.spec.luau` covers defaults and throttle logic with Lune.

## Notes
Key format: `player_<UserId>`. Do not use `DataStoreService` in tests — isolate pure helpers into functions the test can call.

Claimed-by: PC1
Claimed-at: 2026-11-30T12:48:10Z
Blocked: Lune runner path bug in tests/init.luau (PC2-owned) — see tasks/todo/020-integrator-fix-lune-runner.md

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
