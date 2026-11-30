# [CLIENT] State receiver and remote wiring

Owner: CLIENT
Priority: high

## Goal
A `src/Client/controllers/StateController.luau` that owns all server→client remotes and exposes current state to other controllers.

## Acceptance criteria
- [x] Waits for all remotes in `src/Shared/remotes.luau` using `WaitForChild`.
- [x] Calls `GetState` on join and stores the returned `GameState`.
- [x] Listens to `StateUpdated`, `PhaseChanged`, `CashChanged`, `Announcement`, `PowerUnlocked`, `HitFeedback`, `AbilityActivated`, `EnemySnapshot`, `PlayerVitals` and re-broadcasts to local listeners.
- [x] Other controllers read state through `StateController.Get()`; no controller talks to the server directly except input controllers sending intents.

## Notes
Do not edit `src/Shared/**`. Depends on the frozen contract only.
Claimed-by: PC2
Claimed-at: 2026-11-30T12:44:42Z
Completed-by: PC2
Summary: Added StateController (remote wiring, GetState bootstrap, event rebroadcast) with a pure StateStore and 4 passing Lune tests.
