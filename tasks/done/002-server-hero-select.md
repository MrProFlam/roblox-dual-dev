# [SERVER] Hero selection handler

Owner: SERVER
Priority: high

## Goal
Handle `SelectHero`: validate the hero id, persist it, and broadcast the resulting `GameState`.

## Acceptance criteria
- [ ] Only ids in `src/Shared/heroes.luau` are accepted; invalid ids are rejected with an `Announcement` kind `info`.
- [ ] A player cannot change hero after one is saved (unless `/resetdata` was used).
- [ ] On success: save via DataService, fire `StateUpdated`, fire `PhaseChanged(Prep)`, and start the prep countdown via WaveService.
- [ ] Cosmetic style is applied through a server-side hook that the client animation controller can read from `GameState.hero`.

## Notes
Depends on task 001. Keep validation pure so it can be unit tested.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:00:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 8/8 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
