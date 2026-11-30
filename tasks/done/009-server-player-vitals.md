# [SERVER] Player health, death, respawn, and GameState broadcast

Owner: SERVER
Priority: high

## Goal
Track player vitals and keep every client's `GameState` current.

## Acceptance criteria
- [ ] `PlayerVitals` fires health/maxHealth; server owns health and applies enemy damage.
- [ ] On death: enter `Dead` phase, wait `Config.RespawnSeconds`, respawn at base with full health.
- [ ] `StateUpdated` fires whenever cash, phase, wave, hero, ranks, or health changes.
- [ ] `GetState` RemoteFunction returns a complete `GameState` for late joiners.

## Notes
Depends on 001, 003.

Claimed-by: PC1
Claimed-at: 2026-11-30T14:00:25Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 32/32 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
